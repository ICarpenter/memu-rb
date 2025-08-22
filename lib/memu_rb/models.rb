# frozen_string_literal: true

require 'dry-struct'
require 'active_support/inflector'

module MemuRb
  module Types
    include Dry.Types()
  end

  # Base class for all models with case conversion support
  class BaseStruct < Dry::Struct
    transform_keys(&:to_sym)

    # Convert camelCase keys to snake_case for API requests
    def self.from_camel_case(attributes)
      converted = {}
      attributes.each do |key, value|
        snake_key = key.to_s.underscore.to_sym
        converted[snake_key] = value
      end
      new(converted)
    end

    # Convert to camelCase for API responses
    def to_camel_case
      result = {}
      to_h.each do |key, value|
        camel_key = key.to_s.camelize(:lower)
        result[camel_key] = value
      end
      result
    end
  end

  # Request model for memorize conversation API
  class MemorizeRequest < BaseStruct
    attribute? :conversation_text, Types::String
    attribute?(:conversation, Types::Array.default { [] })
    attribute :user_id, Types::String
    attribute :user_name, Types::String
    attribute :agent_id, Types::String
    attribute :agent_name, Types::String
    attribute? :session_date, Types::String
  end

  # Response model for memorize conversation API
  class MemorizeResponse < BaseStruct
    attribute :task_id, Types::String
    attribute :status, Types::String
    attribute :message, Types::String
  end

  # Response model for memorize task status API
  class MemorizeTaskStatusResponse < BaseStruct
    attribute :task_id, Types::String
    attribute :status, Types::String
    attribute? :detail_info, Types::String
  end

  # Error detail model for validation errors
  class ErrorDetail < BaseStruct
    attribute :loc, Types::Array
    attribute :msg, Types::String
    attribute :type, Types::String
  end

  # Validation error response model
  class ValidationError < BaseStruct
    attribute :detail, Types::Array.of(ErrorDetail)
  end

  # Request model for default categories API
  class DefaultCategoriesRequest < BaseStruct
    attribute :user_id, Types::String
    attribute :agent_id, Types::String
    attribute? :include_inactive, Types::Bool.default(false)
    attribute? :want_summary, Types::Bool.default(true)
  end

  # Memory item model
  class MemoryItem < BaseStruct
    attribute :memory_id, Types::String
    attribute :category, Types::String
    attribute :content, Types::String
    attribute :happened_at, Types::String
    attribute :created_at, Types::String
    attribute :updated_at, Types::String
  end

  # Category response model
  class CategoryResponse < BaseStruct
    attribute :name, Types::String
    attribute :type, Types::String
    attribute :user_id, Types::String
    attribute :agent_id, Types::String
    attribute? :description, Types::String
    attribute :is_active, Types::Bool
    attribute? :memories, Types::Array.of(MemoryItem).default([].freeze)
    attribute :memory_count, Types::Integer
    attribute? :summary, Types::String
  end

  # Response model for default categories API
  class DefaultCategoriesResponse < BaseStruct
    attribute :categories, Types::Array.of(CategoryResponse).default([].freeze)
    attribute :total_categories, Types::Integer
  end

  # Request model for related memory items API
  class RelatedMemoryItemsRequest < BaseStruct
    attribute :user_id, Types::String
    attribute :agent_id, Types::String
    attribute :query, Types::String
    attribute? :top_k, Types::Integer.default(10)
    attribute? :min_similarity, Types::Coercible::Float.default(0.5)
    attribute? :include_categories, Types::Array.of(Types::String).default([].freeze)
  end

  # Related memory with similarity score
  class RelatedMemory < BaseStruct
    attribute :memory, MemoryItem
    attribute :user_id, Types::String
    attribute :agent_id, Types::String
    attribute :similarity_score, Types::Coercible::Float
  end

  # Response model for related memory items API
  class RelatedMemoryItemsResponse < BaseStruct
    attribute :related_memories, Types::Array.of(RelatedMemory).default([].freeze)
    attribute :query, Types::String
    attribute :total_found, Types::Integer
    attribute :search_params, Types::Hash.default({}.freeze)
  end

  # Request model for related clustered categories API
  class RelatedClusteredCategoriesRequest < BaseStruct
    attribute :user_id, Types::String
    attribute :agent_id, Types::String
    attribute :category_query, Types::String
    attribute? :top_k, Types::Integer.default(10)
    attribute? :min_similarity, Types::Coercible::Float.default(0.5)
    attribute? :want_summary, Types::Bool.default(true)
  end

  # Clustered category model
  class ClusteredCategory < BaseStruct
    attribute :name, Types::String
    attribute :type, Types::String
    attribute :user_id, Types::String
    attribute :agent_id, Types::String
    attribute? :description, Types::String
    attribute :is_active, Types::Bool
    attribute :similarity_score, Types::Coercible::Float
    attribute? :summary, Types::String
  end

  # Response model for related clustered categories API
  class RelatedClusteredCategoriesResponse < BaseStruct
    attribute :clustered_categories, Types::Array.of(ClusteredCategory).default([].freeze)
    attribute :category_query, Types::String
    attribute :total_categories_found, Types::Integer
    attribute :search_params, Types::Hash.default({}.freeze)
  end

  # Request model for delete memory API
  class DeleteMemoryRequest < BaseStruct
    attribute :user_id, Types::String
    attribute :agent_id, Types::String
  end

  # Response model for delete memory API
  class DeleteMemoryResponse < BaseStruct
    attribute :success, Types::Bool
    attribute :deleted_count, Types::Integer
  end

  # Request model for memorize task summary ready API
  class MemorizeTaskSummaryReadyRequest < BaseStruct
    attribute? :group, Types::String.default('all')
  end

  # Response model for memorize task summary ready API
  class MemorizeTaskSummaryReadyResponse < BaseStruct
    attribute :all_ready, Types::Bool
    attribute :category_ready, Types::Hash.default({}.freeze)

    # Override to handle string keys in category_ready hash
    def initialize(attributes = {})
      super.tap do |instance|
        if attributes[:category_ready] || attributes[:categoryReady]
          raw_category_ready = attributes[:category_ready] || attributes[:categoryReady] || {}
          @category_ready = {}
          raw_category_ready.each do |key, value|
            @category_ready[key.to_s] = value
          end
        end
      end
    end
  end
end
