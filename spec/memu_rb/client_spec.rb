# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MemuRb::MemuClient do
  let(:config) do
    {
      base_url: 'http://localhost:8000',
      api_key: 'test-api-key',
      timeout: 30_000,
      max_retries: 3
    }
  end

  let(:client) { described_class.new(config) }

  # Simple test to verify WebMock is working
  it 'can make a simple HTTP request with WebMock' do
    stub_request(:get, 'http://localhost:8000/test')
      .to_return(status: 200, body: '{"test": "response"}')
    
    response = HTTParty.get('http://localhost:8000/test')
    expect(response.code).to eq(200)
    expect(response.body).to eq('{"test": "response"}')
  end

  describe '#initialize' do
    context 'with valid configuration' do
      it 'initializes successfully' do
        expect { described_class.new(config) }.not_to raise_error
      end

      it 'sets the base URL with trailing slash' do
        expect(client.base_url).to end_with('/')
      end

      it 'configures HTTParty headers' do
        expect(described_class.headers['Authorization']).to eq('Bearer test-api-key')
        expect(described_class.headers['Content-Type']).to eq('application/json')
        expect(described_class.headers['Accept']).to eq('application/json')
      end
    end

    context 'with missing base_url' do
      it 'raises ArgumentError' do
        expect { described_class.new(api_key: 'test') }.to raise_error(ArgumentError, /baseUrl is required/)
      end
    end

    context 'with missing api_key' do
      it 'raises ArgumentError' do
        expect { described_class.new(base_url: 'http://localhost:8000') }.to raise_error(ArgumentError, /apiKey is required/)
      end
    end

    context 'with environment variables' do
      before do
        ENV['MEMU_API_BASE_URL'] = 'http://env-test.com'
        ENV['MEMU_API_KEY'] = 'env-api-key'
      end

      after do
        ENV.delete('MEMU_API_BASE_URL')
        ENV.delete('MEMU_API_KEY')
      end

      it 'uses environment variables when config is not provided' do
        client = described_class.new
        expect(client.base_url).to eq('http://env-test.com/')
        expect(client.api_key).to eq('env-api-key')
      end
    end
  end

  describe '#memorize_conversation' do
    let(:conversation_text) { 'Hello, how are you?' }
    let(:user_id) { 'user123' }
    let(:user_name) { 'John Doe' }
    let(:agent_id) { 'agent456' }
    let(:agent_name) { 'Assistant' }

    context 'with string conversation' do
      before do
        stub_request(:post, 'http://localhost:8000/api/v1/memory/memorize')
          .to_return(
            status: 200,
            body: {
              task_id: 'task123',
              status: 'PENDING',
              message: 'Task started successfully'
            }.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'sends memorization request with string conversation' do
        response = client.memorize_conversation(
          conversation_text, user_id, user_name, agent_id, agent_name
        )

        expect(response).to be_a(MemuRb::MemorizeResponse)
        expect(response.task_id).to eq('task123')
        expect(response.status).to eq('PENDING')
        expect(response.message).to eq('Task started successfully')
      end
    end

    context 'with array conversation' do
      let(:conversation_array) do
        [
          { role: 'user', content: 'Hello' },
          { role: 'assistant', content: 'Hi there!' }
        ]
      end

      before do
        stub_request(:post, 'http://localhost:8000/api/v1/memory/memorize')
          .with(
            body: hash_including(
              conversation: conversation_array,
              user_id: user_id,
              user_name: user_name,
              agent_id: agent_id,
              agent_name: agent_name
            ),
            headers: { 'Authorization' => 'Bearer test-api-key' }
          )
          .to_return(
            status: 200,
            body: {
              task_id: 'task123',
              status: 'PENDING',
              message: 'Task started successfully'
            }.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'sends memorization request with array conversation' do
        response = client.memorize_conversation(
          conversation_array, user_id, user_name, agent_id, agent_name
        )

        expect(response).to be_a(MemuRb::MemorizeResponse)
        expect(response.task_id).to eq('task123')
      end
    end

    context 'with invalid conversation type' do
      it 'raises MemuValidationException' do
        expect do
          client.memorize_conversation(
            nil, user_id, user_name, agent_id, agent_name
          )
        end.to raise_error(MemuRb::MemuValidationException, /Conversation must be a string/)
      end
    end
  end

  describe '#get_task_status' do
    let(:task_id) { 'task123' }

    before do
      stub_request(:get, "http://localhost:8000/api/v1/memory/memorize/status/#{task_id}")
        .with(headers: { 'Authorization' => 'Bearer test-api-key' })
        .to_return(
          status: 200,
          body: {
            task_id: task_id,
            status: 'SUCCESS',
            detail_info: 'Task completed successfully'
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
    end

    it 'retrieves task status' do
      response = client.get_task_status(task_id)

      expect(response).to be_a(MemuRb::MemorizeTaskStatusResponse)
      expect(response.task_id).to eq(task_id)
      expect(response.status).to eq('SUCCESS')
      expect(response.detail_info).to eq('Task completed successfully')
    end
  end

  describe '#get_task_summary_ready' do
    let(:task_id) { 'task123' }

    before do
      stub_request(:post, "http://localhost:8000/api/v1/memory/memorize/status/#{task_id}/summary")
        .with(
          body: { group: 'basic' }.to_json,
          headers: { 'Authorization' => 'Bearer test-api-key' }
        )
        .to_return(
          status: 200,
          body: {
            all_ready: true,
            category_ready: { 'basic' => true, 'advanced' => false }
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
    end

    it 'retrieves task summary ready status' do
      response = client.get_task_summary_ready(task_id)

      expect(response).to be_a(MemuRb::MemorizeTaskSummaryReadyResponse)
      expect(response.all_ready).to be true
      expect(response.category_ready).to eq({ 'basic' => true, 'advanced' => false })
    end
  end

  describe '#retrieve_default_categories' do
    let(:options) do
      {
        user_id: 'user123',
        agent_id: 'agent456',
        include_inactive: false,
        want_summary: true
      }
    end

    before do
      stub_request(:post, 'http://localhost:8000/api/v1/memory/retrieve/default-categories')
        .with(
          body: {
            user_id: 'user123',
            agent_id: 'agent456',
            include_inactive: false,
            want_summary: true
          }.to_json,
          headers: { 'Authorization' => 'Bearer test-api-key' }
        )
        .to_return(
          status: 200,
          body: {
            categories: [
              {
                name: 'General',
                type: 'basic',
                user_id: 'user123',
                agent_id: 'agent456',
                is_active: true,
                memory_count: 5,
                summary: 'General conversation summary'
              }
            ],
            total_categories: 1
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
    end

    it 'retrieves default categories' do
      response = client.retrieve_default_categories(options)

      expect(response).to be_a(MemuRb::DefaultCategoriesResponse)
      expect(response.total_categories).to eq(1)
      expect(response.categories.length).to eq(1)
      expect(response.categories.first.name).to eq('General')
    end
  end

  describe '#retrieve_related_memory_items' do
    let(:options) do
      {
        user_id: 'user123',
        agent_id: 'agent456',
        query: 'test query',
        top_k: 10,
        min_similarity: 0.3,
        include_categories: ['general']
      }
    end

    before do
      stub_request(:post, 'http://localhost:8000/api/v1/memory/retrieve/related-memory-items')
        .with(
          body: {
            user_id: 'user123',
            agent_id: 'agent456',
            query: 'test query',
            top_k: 10,
            min_similarity: 0.3,
            include_categories: ['general']
          }.to_json,
          headers: { 'Authorization' => 'Bearer test-api-key' }
        )
        .to_return(
          status: 200,
          body: {
            related_memories: [
              {
                memory: {
                  memory_id: 'mem123',
                  category: 'general',
                  content: 'Test memory content',
                  happened_at: '2024-01-01T00:00:00Z',
                  created_at: '2024-01-01T00:00:00Z',
                  updated_at: '2024-01-01T00:00:00Z'
                },
                user_id: 'user123',
                agent_id: 'agent456',
                similarity_score: 0.85
              }
            ],
            query: 'test query',
            total_found: 1,
            search_params: {}
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
    end

    it 'retrieves related memory items' do
      response = client.retrieve_related_memory_items(options)

      expect(response).to be_a(MemuRb::RelatedMemoryItemsResponse)
      expect(response.total_found).to eq(1)
      expect(response.query).to eq('test query')
      expect(response.related_memories.length).to eq(1)
      expect(response.related_memories.first.similarity_score).to eq(0.85)
    end
  end

  describe '#retrieve_related_clustered_categories' do
    let(:options) do
      {
        user_id: 'user123',
        agent_id: 'agent456',
        category_query: 'test category',
        top_k: 5,
        min_similarity: 0.3
      }
    end

    before do
      stub_request(:post, 'http://localhost:8000/api/v1/memory/retrieve/related-clustered-categories')
        .with(
          headers: { 'Authorization' => 'Bearer test-api-key' }
        )
        .to_return(
          status: 200,
          body: {
            clustered_categories: [
              {
                name: 'Test Category',
                type: 'basic',
                user_id: 'user123',
                agent_id: 'agent456',
                is_active: true,
                similarity_score: 0.9,
                summary: 'Test category summary'
              }
            ],
            category_query: 'test category',
            total_categories_found: 1,
            search_params: {}
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
    end

    it 'retrieves related clustered categories' do
      response = client.retrieve_related_clustered_categories(options)

      expect(response).to be_a(MemuRb::RelatedClusteredCategoriesResponse)
      expect(response.total_categories_found).to eq(1)
      expect(response.category_query).to eq('test category')
      expect(response.clustered_categories.length).to eq(1)
      expect(response.clustered_categories.first.similarity_score).to eq(0.9)
    end
  end

  describe '#delete_memories' do
    let(:options) do
      {
        user_id: 'user123',
        agent_id: 'agent456'
      }
    end

    before do
      stub_request(:post, 'http://localhost:8000/api/v1/memory/delete')
        .with(
          body: {
            user_id: 'user123',
            agent_id: 'agent456'
          }.to_json,
          headers: { 'Authorization' => 'Bearer test-api-key' }
        )
        .to_return(
          status: 200,
          body: {
            success: true,
            deleted_count: 5
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
    end

    it 'deletes memories' do
      response = client.delete_memories(options)

      expect(response).to be_a(MemuRb::DeleteMemoryResponse)
      expect(response.success).to be true
      expect(response.deleted_count).to eq(5)
    end
  end

  describe 'error handling' do
    context 'with 401 error' do
      before do
        stub_request(:post, 'http://localhost:8000/api/v1/memory/memorize')
          .to_return(status: 401)
      end

      it 'raises MemuAuthenticationException' do
        expect do
          client.memorize_conversation('test', 'user', 'name', 'agent', 'name')
        end.to raise_error(MemuRb::MemuAuthenticationException, /Authentication failed/)
      end
    end

    context 'with 422 error' do
      before do
        stub_request(:post, 'http://localhost:8000/api/v1/memory/memorize')
          .to_return(
            status: 422,
            body: { detail: [{ msg: 'Validation error' }] }.to_json
          )
      end

      it 'raises MemuValidationException' do
        expect do
          client.memorize_conversation('test', 'user', 'name', 'agent', 'name')
        end.to raise_error(MemuRb::MemuValidationException, /Validation error/)
      end
    end

    context 'with connection error' do
      before do
        stub_request(:post, 'http://localhost:8000/api/v1/memory/memorize')
          .to_raise(Errno::ECONNREFUSED.new('Connection refused'))
      end

      it 'raises MemuConnectionException after retries' do
        expect do
          client.memorize_conversation('test', 'user', 'name', 'agent', 'name')
        end.to raise_error(MemuRb::MemuConnectionException, /Unexpected error/)
      end
    end
  end
end 