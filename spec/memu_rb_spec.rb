# frozen_string_literal: true

RSpec.describe MemuRb do
  it "has a version number" do
    expect(MemuRb::VERSION).not_to be nil
  end

  it "can create a client" do
    client = MemuRb::MemuClient.new(
      base_url: 'http://localhost:8000',
      api_key: 'test-key'
    )
    expect(client).to be_a(MemuRb::MemuClient)
  end

  it "can create model instances" do
    request = MemuRb::MemorizeRequest.new(
      conversation_text: 'test',
      user_id: 'user123',
      user_name: 'Test User',
      agent_id: 'agent123',
      agent_name: 'Test Agent'
    )
    expect(request).to be_a(MemuRb::MemorizeRequest)
    expect(request.user_id).to eq('user123')
  end

  it "can create exception instances" do
    exception = MemuRb::MemuAPIException.new('test error', 500)
    expect(exception).to be_a(MemuRb::MemuAPIException)
    expect(exception.message).to eq('test error')
    expect(exception.status_code).to eq(500)
  end
end 