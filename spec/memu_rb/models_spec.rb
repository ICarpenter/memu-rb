# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'MemuRb Models' do
  describe MemuRb::MemorizeRequest do
    let(:attributes) do
      {
        conversation_text: 'Hello, how are you?',
        user_id: 'user123',
        user_name: 'John Doe',
        agent_id: 'agent456',
        agent_name: 'Assistant',
        session_date: '2024-01-01T00:00:00Z'
      }
    end

    it 'initializes with attributes' do
      request = described_class.new(attributes)
      
      expect(request.conversation_text).to eq('Hello, how are you?')
      expect(request.user_id).to eq('user123')
      expect(request.user_name).to eq('John Doe')
      expect(request.agent_id).to eq('agent456')
      expect(request.agent_name).to eq('Assistant')
      expect(request.session_date).to eq('2024-01-01T00:00:00Z')
    end

    it 'converts to hash' do
      request = described_class.new(attributes)
      hash = request.to_h
      
      # The model includes conversation with default empty array
      expected_hash = attributes.merge(conversation: [])
      expect(hash).to eq(expected_hash)
    end

    it 'removes nil values from hash' do
      # conversation_text is optional, so we can omit it instead of setting to nil
      request = described_class.new(attributes.except(:conversation_text))
      hash = request.to_h
      
      expect(hash).not_to have_key(:conversation_text)
      expect(hash).to have_key(:user_id)
    end
  end

  describe MemuRb::MemorizeResponse do
    let(:attributes) do
      {
        task_id: 'task123',
        status: 'PENDING',
        message: 'Task started successfully'
      }
    end

    it 'initializes with attributes' do
      response = described_class.new(attributes)
      
      expect(response.task_id).to eq('task123')
      expect(response.status).to eq('PENDING')
      expect(response.message).to eq('Task started successfully')
    end
  end

  describe MemuRb::MemorizeTaskStatusResponse do
    let(:attributes) do
      {
        task_id: 'task123',
        status: 'SUCCESS',
        detail_info: 'Task completed successfully'
      }
    end

    it 'initializes with attributes' do
      response = described_class.new(attributes)
      
      expect(response.task_id).to eq('task123')
      expect(response.status).to eq('SUCCESS')
      expect(response.detail_info).to eq('Task completed successfully')
    end
  end

  describe MemuRb::DefaultCategoriesRequest do
    let(:attributes) do
      {
        user_id: 'user123',
        agent_id: 'agent456',
        include_inactive: false,
        want_summary: true
      }
    end

    it 'initializes with attributes' do
      request = described_class.new(attributes)
      
      expect(request.user_id).to eq('user123')
      expect(request.agent_id).to eq('agent456')
      expect(request.include_inactive).to be false
      expect(request.want_summary).to be true
    end

    it 'sets default values' do
      request = described_class.new(user_id: 'user123', agent_id: 'agent456')
      
      expect(request.include_inactive).to be false
      expect(request.want_summary).to be true
    end

    it 'converts to hash' do
      request = described_class.new(attributes)
      hash = request.to_h
      
      expect(hash).to eq(attributes)
    end
  end

  describe MemuRb::MemoryItem do
    let(:attributes) do
      {
        memory_id: 'mem123',
        category: 'general',
        content: 'Test memory content',
        happened_at: '2024-01-01T00:00:00Z',
        created_at: '2024-01-01T00:00:00Z',
        updated_at: '2024-01-01T00:00:00Z'
      }
    end

    it 'initializes with attributes' do
      memory = described_class.new(attributes)
      
      expect(memory.memory_id).to eq('mem123')
      expect(memory.category).to eq('general')
      expect(memory.content).to eq('Test memory content')
      expect(memory.happened_at).to eq('2024-01-01T00:00:00Z')
      expect(memory.created_at).to eq('2024-01-01T00:00:00Z')
      expect(memory.updated_at).to eq('2024-01-01T00:00:00Z')
    end
  end

  describe MemuRb::CategoryResponse do
    let(:attributes) do
      {
        name: 'General',
        type: 'basic',
        user_id: 'user123',
        agent_id: 'agent456',
        description: 'General category',
        is_active: true,
        memories: [],
        memory_count: 5,
        summary: 'General summary'
      }
    end

    it 'initializes with attributes' do
      category = described_class.new(attributes)
      
      expect(category.name).to eq('General')
      expect(category.type).to eq('basic')
      expect(category.user_id).to eq('user123')
      expect(category.agent_id).to eq('agent456')
      expect(category.description).to eq('General category')
      expect(category.is_active).to be true
      expect(category.memories).to eq([])
      expect(category.memory_count).to eq(5)
      expect(category.summary).to eq('General summary')
    end
  end

  describe MemuRb::DefaultCategoriesResponse do
    let(:attributes) do
      {
        categories: [{ name: 'General', type: 'basic', user_id: 'user123', agent_id: 'agent456', is_active: true, memory_count: 5 }],
        total_categories: 1
      }
    end

    it 'initializes with attributes' do
      response = described_class.new(attributes)
      
      expect(response.categories.length).to eq(1)
      expect(response.categories.first.name).to eq('General')
      expect(response.total_categories).to eq(1)
    end

    it 'sets default empty array for categories' do
      response = described_class.new(total_categories: 0)
      
      expect(response.categories).to eq([])
    end
  end

  describe MemuRb::RelatedMemoryItemsRequest do
    let(:attributes) do
      {
        user_id: 'user123',
        agent_id: 'agent456',
        query: 'test query',
        top_k: 10,
        min_similarity: 0.5,
        include_categories: ['general']
      }
    end

    it 'initializes with attributes' do
      request = described_class.new(attributes)
      
      expect(request.user_id).to eq('user123')
      expect(request.agent_id).to eq('agent456')
      expect(request.query).to eq('test query')
      expect(request.top_k).to eq(10)
      expect(request.min_similarity).to eq(0.5)
      expect(request.include_categories).to eq(['general'])
    end

    it 'sets default values' do
      request = described_class.new(user_id: 'user123', agent_id: 'agent456', query: 'test')
      
      expect(request.top_k).to eq(10)
      expect(request.min_similarity).to eq(0.5)
    end

    it 'converts to hash' do
      request = described_class.new(attributes)
      hash = request.to_h
      
      expect(hash).to eq(attributes)
    end
  end

  describe MemuRb::RelatedMemory do
    let(:memory) { MemuRb::MemoryItem.new(memory_id: 'mem123', category: 'general', content: 'test', happened_at: '2024-01-01T00:00:00Z', created_at: '2024-01-01T00:00:00Z', updated_at: '2024-01-01T00:00:00Z') }
    let(:attributes) do
      {
        memory: memory,
        user_id: 'user123',
        agent_id: 'agent456',
        similarity_score: 0.85
      }
    end

    it 'initializes with attributes' do
      related_memory = described_class.new(attributes)
      
      expect(related_memory.memory).to eq(memory)
      expect(related_memory.user_id).to eq('user123')
      expect(related_memory.agent_id).to eq('agent456')
      expect(related_memory.similarity_score).to eq(0.85)
    end
  end

  describe MemuRb::RelatedMemoryItemsResponse do
    let(:memory) { MemuRb::MemoryItem.new(memory_id: 'mem123', category: 'general', content: 'test', happened_at: '2024-01-01T00:00:00Z', created_at: '2024-01-01T00:00:00Z', updated_at: '2024-01-01T00:00:00Z') }
    let(:related_memory) { MemuRb::RelatedMemory.new(memory: memory, user_id: 'user123', agent_id: 'agent456', similarity_score: 0.5) }
    let(:attributes) do
      {
        related_memories: [related_memory],
        query: 'test query',
        total_found: 1,
        search_params: { param: 'value' }
      }
    end

    it 'initializes with attributes' do
      response = described_class.new(attributes)
      
      expect(response.related_memories.length).to eq(1)
      expect(response.query).to eq('test query')
      expect(response.total_found).to eq(1)
      expect(response.search_params).to eq({ param: 'value' })
    end

    it 'sets default values' do
      response = described_class.new(query: 'test', total_found: 0)
      
      expect(response.related_memories).to eq([])
      expect(response.search_params).to eq({})
    end
  end

  describe MemuRb::RelatedClusteredCategoriesRequest do
    let(:attributes) do
      {
        user_id: 'user123',
        agent_id: 'agent456',
        category_query: 'test category',
        top_k: 10,
        min_similarity: 0.5,
        want_summary: true
      }
    end

    it 'initializes with attributes' do
      request = described_class.new(attributes)
      
      expect(request.user_id).to eq('user123')
      expect(request.agent_id).to eq('agent456')
      expect(request.category_query).to eq('test category')
      expect(request.top_k).to eq(10)
      expect(request.min_similarity).to eq(0.5)
      expect(request.want_summary).to be true
    end

    it 'sets default values' do
      request = described_class.new(user_id: 'user123', agent_id: 'agent456', category_query: 'test')
      
      expect(request.top_k).to eq(10)
      expect(request.min_similarity).to eq(0.5)
    end

    it 'converts to hash' do
      request = described_class.new(attributes)
      hash = request.to_h
      
      expect(hash).to eq(attributes)
    end
  end

  describe MemuRb::ClusteredCategory do
    let(:attributes) do
      {
        name: 'Test Category',
        type: 'basic',
        user_id: 'user123',
        agent_id: 'agent456',
        description: 'Test description',
        is_active: true,
        similarity_score: 0.9,
        summary: 'Test summary'
      }
    end

    it 'initializes with attributes' do
      category = described_class.new(attributes)
      
      expect(category.name).to eq('Test Category')
      expect(category.type).to eq('basic')
      expect(category.user_id).to eq('user123')
      expect(category.agent_id).to eq('agent456')
      expect(category.description).to eq('Test description')
      expect(category.is_active).to be true
      expect(category.similarity_score).to eq(0.9)
      expect(category.summary).to eq('Test summary')
    end
  end

  describe MemuRb::RelatedClusteredCategoriesResponse do
    let(:clustered_category) { MemuRb::ClusteredCategory.new(name: 'Test', type: 'basic', user_id: 'user123', agent_id: 'agent456', is_active: true, similarity_score: 0.5) }
    let(:attributes) do
      {
        clustered_categories: [clustered_category],
        category_query: 'test query',
        total_categories_found: 1,
        search_params: { param: 'value' }
      }
    end

    it 'initializes with attributes' do
      response = described_class.new(attributes)
      
      expect(response.clustered_categories.length).to eq(1)
      expect(response.category_query).to eq('test query')
      expect(response.total_categories_found).to eq(1)
      expect(response.search_params).to eq({ param: 'value' })
    end

    it 'sets default values' do
      response = described_class.new(category_query: 'test', total_categories_found: 0)
      
      expect(response.clustered_categories).to eq([])
      expect(response.search_params).to eq({})
    end
  end

  describe MemuRb::DeleteMemoryRequest do
    let(:attributes) do
      {
        user_id: 'user123',
        agent_id: 'agent456'
      }
    end

    it 'initializes with attributes' do
      request = described_class.new(attributes)
      
      expect(request.user_id).to eq('user123')
      expect(request.agent_id).to eq('agent456')
    end

    it 'converts to hash' do
      request = described_class.new(attributes)
      hash = request.to_h
      
      expect(hash).to eq(attributes)
    end
  end

  describe MemuRb::DeleteMemoryResponse do
    let(:attributes) do
      {
        success: true,
        deleted_count: 5
      }
    end

    it 'initializes with attributes' do
      response = described_class.new(attributes)
      
      expect(response.success).to be true
      expect(response.deleted_count).to eq(5)
    end
  end

  describe MemuRb::MemorizeTaskSummaryReadyRequest do
    let(:attributes) do
      {
        group: 'advanced'
      }
    end

    it 'initializes with attributes' do
      request = described_class.new(attributes)
      
      expect(request.group).to eq('advanced')
    end

    it 'sets default group value' do
      request = described_class.new
      
      expect(request.group).to eq('all')
    end

    it 'converts to hash' do
      request = described_class.new(attributes)
      hash = request.to_h
      
      expect(hash).to eq(attributes)
    end
  end

  describe MemuRb::MemorizeTaskSummaryReadyResponse do
    let(:attributes) do
      {
        all_ready: true,
        category_ready: { 'basic' => true, 'advanced' => false }
      }
    end

    it 'initializes with attributes' do
      response = described_class.new(attributes)
      
      expect(response.all_ready).to be true
      expect(response.category_ready).to eq({ 'basic' => true, 'advanced' => false })
    end

    it 'sets default empty hash for category_ready' do
      response = described_class.new(all_ready: false)
      
      expect(response.category_ready).to eq({})
    end
  end
end 