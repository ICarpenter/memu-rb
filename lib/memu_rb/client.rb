# frozen_string_literal: true

require 'httparty'
require 'json'
require 'active_support/inflector'
require 'logger'
require_relative 'exceptions'
require_relative 'models'

module MemuRb
  # Configuration options for MemuClient
  class MemuClientConfig
    attr_accessor :base_url, :api_key, :timeout, :max_retries, :http_options, :logger

    def initialize(attributes = {})
      @base_url = attributes[:base_url] || ENV.fetch('MEMU_API_BASE_URL', nil)
      @api_key = attributes[:api_key] || ENV.fetch('MEMU_API_KEY', nil)
      @timeout = attributes[:timeout] || 30_000 # 30 seconds
      @max_retries = attributes[:max_retries] || 3
      @http_options = attributes[:http_options] || {}
      @logger = attributes[:logger] || Logger.new($stdout)
    end
  end

  # HTTP client for MemU API services
  class MemuClient
    include HTTParty

    attr_reader :base_url, :api_key, :timeout, :max_retries, :logger

    def initialize(config = {})
      config_obj = config.is_a?(MemuClientConfig) ? config : MemuClientConfig.new(config)

      @base_url = config_obj.base_url
      @api_key = config_obj.api_key
      @timeout = config_obj.timeout
      @max_retries = config_obj.max_retries
      @logger = config_obj.logger

      # Validate configuration before proceeding
      validate_config!

      # Ensure base_url ends with /
      @base_url += '/' unless @base_url.end_with?('/')

      # Configure HTTParty headers
      self.class.headers(
        'User-Agent' => 'MemU-Ruby-SDK/0.1.0',
        'Content-Type' => 'application/json',
        'Accept' => 'application/json',
        'Authorization' => "Bearer #{@api_key}"
      )

      @logger.info("MemU SDK client initialized with baseUrl: #{@base_url}")
    end

    # Start a Celery task to memorize conversation text with agent processing
    def memorize_conversation(conversation, user_id, user_name, agent_id, agent_name, session_date = nil)
      conversation_data = {}

      if conversation.is_a?(String)
        conversation_data[:conversation_text] = conversation
      elsif conversation.is_a?(Array)
        conversation_data[:conversation] = conversation
      else
        raise MemuValidationException.new(
          'Conversation must be a string for flatten text, or an array of objects for structured messages'
        )
      end

      current_date = session_date || Time.now.iso8601

      @logger.debug("Conversation data: #{conversation_data.inspect}")
      @logger.debug("Conversation: #{conversation_data[:conversation]}")
      @logger.debug("Conversation text: #{conversation_data[:conversation_text]}")

      # Create request data using dry-struct
      request_data = MemorizeRequest.new({
        conversation_text: conversation_data[:conversation_text],
        conversation: conversation_data[:conversation],
        user_id: user_id,
        user_name: user_name,
        agent_id: agent_id,
        agent_name: agent_name,
        session_date: current_date
      }.compact)

      @logger.info("Starting memorization for user #{user_id} and agent #{agent_id}")

      @logger.debug("Request data: #{request_data.to_h.to_json}")

      # Make API request
      response_data = make_request(
        method: :post,
        url: 'api/v1/memory/memorize',
        body: request_data.to_h.to_json
      )

      # Convert response using dry-struct
      response = MemorizeResponse.from_camel_case(response_data)
      @logger.info("Memorization task started: #{response.task_id}")

      response
    rescue HTTParty::ResponseError
      raise
    rescue MemuValidationException, MemuAPIException, MemuConnectionException, MemuAuthenticationException
      raise
    rescue StandardError => e
      raise MemuValidationException.new("Request validation failed: #{e.message}")
    end

    # Get the status of a memorization task
    def get_task_status(task_id)
      @logger.info("Getting status for task: #{task_id}")

      # Make API request
      response_data = make_request(
        method: :get,
        url: "api/v1/memory/memorize/status/#{task_id}"
      )

      # Convert response using dry-struct
      response = MemorizeTaskStatusResponse.from_camel_case(response_data)
      @logger.info("Task #{task_id} status: #{response.status}")

      response
    rescue HTTParty::ResponseError
      raise
    rescue MemuValidationException, MemuAPIException, MemuConnectionException, MemuAuthenticationException
      raise
    rescue StandardError => e
      raise MemuValidationException.new("Response validation failed: #{e.message}")
    end

    # Get the summary ready status of a memorization task
    def get_task_summary_ready(task_id, group = 'basic')
      # Create request data using dry-struct
      request_data = MemorizeTaskSummaryReadyRequest.new(group: group)

      @logger.info("Getting summary ready status for task: #{task_id}")

      # Make API request
      response_data = make_request(
        method: :post,
        url: "api/v1/memory/memorize/status/#{task_id}/summary",
        body: request_data.to_h.to_json
      )

      # Convert response using dry-struct
      response = MemorizeTaskSummaryReadyResponse.from_camel_case(response_data)
      @logger.info("Task #{task_id} summary ready: #{response.all_ready}")

      response
    rescue HTTParty::ResponseError
      raise
    rescue MemuValidationException, MemuAPIException, MemuConnectionException, MemuAuthenticationException
      raise
    rescue StandardError => e
      raise MemuValidationException.new("Response validation failed: #{e.message}")
    end

    # Retrieve default categories for a project
    def retrieve_default_categories(options)
      # Create request data using dry-struct
      request_data = DefaultCategoriesRequest.new(
        user_id: options[:user_id],
        agent_id: options[:agent_id],
        include_inactive: options[:include_inactive] || false,
        want_summary: options[:want_summary] || true
      )

      # Make API request
      response_data = make_request(
        method: :post,
        url: 'api/v1/memory/retrieve/default-categories',
        body: request_data.to_h.to_json
      )

      # Convert response using dry-struct
      response = DefaultCategoriesResponse.from_camel_case(response_data)
      @logger.info("Retrieved #{response.total_categories} categories")

      response
    rescue MemuValidationException, MemuAPIException, MemuConnectionException, MemuAuthenticationException, HTTParty::ResponseError
      raise
    rescue StandardError => e
      raise MemuValidationException.new("Request validation failed: #{e.message}")
    end

    # Retrieve related memory items for a user query
    def retrieve_related_memory_items(options)
      # Create request data using dry-struct
      request_data = RelatedMemoryItemsRequest.new(
        user_id: options[:user_id],
        agent_id: options[:agent_id],
        query: options[:query],
        top_k: options[:top_k] || 10,
        min_similarity: options[:min_similarity] || 0.5,
        include_categories: options[:include_categories]
      )

      @logger.info("Retrieving related memories for user #{options[:user_id]}, query: '#{options[:query]}'")

      # Make API request
      response_data = make_request(
        method: :post,
        url: 'api/v1/memory/retrieve/related-memory-items',
        body: request_data.to_h.to_json
      )

      # Convert response using dry-struct
      response = RelatedMemoryItemsResponse.from_camel_case(response_data)
      @logger.info("Retrieved #{response.total_found} related memories")

      response
    rescue HTTParty::ResponseError
      raise
    rescue MemuValidationException, MemuAPIException, MemuConnectionException, MemuAuthenticationException
      raise
    rescue StandardError => e
      raise MemuValidationException.new("Request validation failed: #{e.message}")
    end

    # Retrieve related clustered categories for a user
    def retrieve_related_clustered_categories(options)
      # Create request data using dry-struct
      request_data = RelatedClusteredCategoriesRequest.new(
        user_id: options[:user_id],
        agent_id: options[:agent_id],
        category_query: options[:category_query],
        top_k: options[:top_k] || 10,
        min_similarity: options[:min_similarity] || 0.5
      )

      @logger.info("Retrieving clustered categories for user #{options[:user_id]}, query: '#{options[:category_query]}'")

      # Make API request
      response_data = make_request(
        method: :post,
        url: 'api/v1/memory/retrieve/related-clustered-categories',
        body: request_data.to_h.to_json
      )

      # Convert response using dry-struct
      response = RelatedClusteredCategoriesResponse.from_camel_case(response_data)
      @logger.info("Retrieved #{response.total_categories_found} clustered categories")

      response
    rescue HTTParty::ResponseError
      raise
    rescue MemuValidationException, MemuAPIException, MemuConnectionException, MemuAuthenticationException
      raise
    rescue StandardError => e
      raise MemuValidationException.new("Request validation failed: #{e.message}")
    end

    # Delete memories for a given user
    def delete_memories(options)
      # Create request data using dry-struct
      request_data = DeleteMemoryRequest.new(
        user_id: options[:user_id],
        agent_id: options[:agent_id]
      )

      @logger.info("Deleting memories for user #{options[:user_id]}" +
           (options[:agent_id] ? " and agent #{options[:agent_id]}" : ' (all agents)'))

      # Make API request
      response_data = make_request(
        method: :post,
        url: 'api/v1/memory/delete',
        body: request_data.to_h.to_json
      )

      # Convert response using dry-struct
      response = DeleteMemoryResponse.from_camel_case(response_data)
      @logger.info("Successfully deleted memories: #{response.deleted_count} memories deleted")

      response
    rescue HTTParty::ResponseError
      raise
    rescue MemuValidationException, MemuAPIException, MemuConnectionException, MemuAuthenticationException
      raise
    rescue StandardError => e
      raise MemuValidationException.new("Request validation failed: #{e.message}")
    end

    private

    def validate_config!
      if @base_url.nil? || @base_url.empty?
        raise ArgumentError.new(
          'baseUrl is required. Set MEMU_API_BASE_URL environment variable or pass baseUrl in config.'
        )
      end

      return unless @api_key.nil? || @api_key.empty?

      raise ArgumentError.new(
        'apiKey is required. Set MEMU_API_KEY environment variable or pass apiKey in config.'
      )
    end

    # Make HTTP request with error handling and retries
    def make_request(options)
      for attempt in 0..@max_retries
        begin
          @logger.debug("Making #{options[:method].to_s.upcase} request to #{options[:url]} (attempt #{attempt + 1})")

          # Add timeout to options and construct full URL
          request_options = options.merge(timeout: @timeout / 1000)
          full_url = "#{@base_url}#{options[:url]}"
          response = self.class.send(options[:method], full_url, request_options)

          # Handle HTTP status codes
          return response.parsed_response if response.code == 200

          # Handle specific error status codes - don't retry these
          if response.code == 422
            error_data = response.parsed_response
            raise MemuValidationException.new(
              "Validation error: #{error_data.to_json}",
              response.code,
              error_data
            )
          elsif response.code == 401
            raise MemuAuthenticationException.new(
              'Authentication failed. Check your API key.',
              response.code
            )
          elsif response.code == 403
            raise MemuAuthenticationException.new(
              'Access forbidden. Check your API key permissions.',
              response.code
            )
          else
            raise MemuAPIException.new(
              "API request failed with status #{response.code}",
              response.code
            )
          end
        rescue HTTParty::ResponseError => e
          # Handle specific HTTP status codes
          if e.response && e.response.code == 422
            error_data = e.response.parsed_response
            raise MemuValidationException.new(
              "Validation error: #{error_data.to_json}",
              e.response.code,
              error_data
            )
          elsif e.response && e.response.code == 401
            raise MemuAuthenticationException.new(
              'Authentication failed. Check your API key.',
              e.response.code
            )
          elsif e.response && e.response.code == 403
            raise MemuAuthenticationException.new(
              'Access forbidden. Check your API key permissions.',
              e.response.code
            )
          elsif e.response
            # Server responded with error status
            error_msg = "API request failed with status #{e.response.code}"
            error_data = e.response.parsed_response
            raise MemuAPIException.new(
              "#{error_msg}: #{error_data.to_json}",
              e.response.code
            )
          elsif attempt == @max_retries
            # Request was made but no response received
            raise MemuConnectionException.new(
              "Connection error after #{@max_retries + 1} attempts: #{e.message}"
            )
          else
            @logger.warn("Request failed (attempt #{attempt + 1}), retrying: #{e.message}")
            next
          end
        rescue MemuValidationException, MemuAuthenticationException, MemuAPIException => e
          # Don't retry these specific exceptions
          raise e
        rescue StandardError => e
          # Non-HTTParty error
          if attempt == @max_retries
            raise MemuConnectionException.new(
              "Unexpected error after #{@max_retries + 1} attempts: #{e.message}"
            )
          else
            @logger.warn("Unexpected error (attempt #{attempt + 1}), retrying: #{e.message}")
            next
          end
        end
      end

      # This should never be reached, but Ruby requires it
      raise MemuConnectionException.new('Maximum retries exceeded')
    end
  end
end
