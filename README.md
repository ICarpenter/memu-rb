# MemuRb

A Ruby gem for the MemU API - a comprehensive memory management system for AI agents and conversations.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'memu-rb'
```

And then execute:

```bash
$ bundle install
```

Or install it yourself as:

```bash
$ gem install memu-rb
```

## Configuration

Set up your API credentials using environment variables:

```bash
export MEMU_API_BASE_URL="https://your-memu-server.com"
export MEMU_API_KEY="your-api-key-here"
```

Or configure them in your application:

```ruby
client = MemuRb::MemuClient.new(
  base_url: 'https://your-memu-server.com',
  api_key: 'your-api-key-here',
  timeout: 30_000,  # 30 seconds
  max_retries: 3
)
```

## Usage

### Basic Setup

```ruby
require 'memu_rb'

# Initialize the client
client = MemuRb::MemuClient.new
```

### Memorizing Conversations

#### With String Conversation
```ruby
# Memorize a conversation as plain text
response = client.memorize_conversation(
  'Hello, how are you? I am doing well, thank you for asking.',
  'user123',
  'John Doe',
  'agent456',
  'Assistant'
)

puts "Task ID: #{response.task_id}"
puts "Status: #{response.status}"
```

#### With Structured Conversation
```ruby
# Memorize a conversation with role-based structure
conversation = [
  { role: 'user', content: 'Hello, how are you?' },
  { role: 'assistant', content: 'I am doing well, thank you for asking!' },
  { role: 'user', content: 'Can you help me with a task?' },
  { role: 'assistant', content: 'Of course! I would be happy to help.' }
]

response = client.memorize_conversation(
  conversation,
  'user123',
  'John Doe',
  'agent456',
  'Assistant'
)
```

### Checking Task Status

```ruby
# Check the status of a memorization task
status = client.get_task_status('task123')
puts "Task Status: #{status.status}"
puts "Detail Info: #{status.detail_info}"
```

### Checking Summary Ready Status

```ruby
# Check if summaries are ready for a task
summary_status = client.get_task_summary_ready('task123', 'basic')
puts "All Ready: #{summary_status.all_ready}"
puts "Category Ready: #{summary_status.category_ready}"
```

### Retrieving Default Categories

```ruby
# Get default categories for a user
categories = client.retrieve_default_categories(
  user_id: 'user123',
  agent_id: 'agent456',
  include_inactive: false,
  want_summary: true
)

puts "Total Categories: #{categories.total_categories}"
categories.categories.each do |category|
  puts "Category: #{category.name}, Type: #{category.type}"
  puts "Memory Count: #{category.memory_count}"
  puts "Summary: #{category.summary}"
end
```

### Retrieving Related Memory Items

```ruby
# Search for related memories
related_memories = client.retrieve_related_memory_items(
  user_id: 'user123',
  agent_id: 'agent456',
  query: 'help with programming',
  top_k: 10,
  min_similarity: 0.3,
  include_categories: ['general', 'technical']
)

puts "Total Found: #{related_memories.total_found}"
related_memories.related_memories.each do |related|
  puts "Memory: #{related.memory.content}"
  puts "Similarity Score: #{related.similarity_score}"
end
```

### Retrieving Related Clustered Categories

```ruby
# Search for related category clusters
clustered_categories = client.retrieve_related_clustered_categories(
  user_id: 'user123',
  agent_id: 'agent456',
  category_query: 'programming help',
  top_k: 5,
  min_similarity: 0.3
)

puts "Total Categories Found: #{clustered_categories.total_categories_found}"
clustered_categories.clustered_categories.each do |category|
  puts "Category: #{category.name}"
  puts "Similarity Score: #{category.similarity_score}"
  puts "Memory Count: #{category.memory_count}"
  puts "Summary: #{category.summary}"
end
```

### Deleting Memories

```ruby
# Delete all memories for a user and agent
result = client.delete_memories(
  user_id: 'user123',
  agent_id: 'agent456'
)

puts "Success: #{result.success}"
puts "Deleted Count: #{result.deleted_count}"

# Delete all memories for a user (across all agents)
result = client.delete_memories(user_id: 'user123')
```

### Error Handling

The SDK provides specific exception classes for different types of errors:

```ruby
begin
  response = client.memorize_conversation(
    'test conversation',
    'user123',
    'John Doe',
    'agent456',
    'Assistant'
  )
rescue MemuRb::MemuAuthenticationException => e
  puts "Authentication failed: #{e.message}"
rescue MemuRb::MemuValidationException => e
  puts "Validation error: #{e.message}"
  puts "Response data: #{e.response_data}"
rescue MemuRb::MemuConnectionException => e
  puts "Connection error: #{e.message}"
rescue MemuRb::MemuAPIException => e
  puts "API error: #{e.message}"
  puts "Status code: #{e.status_code}"
end
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/yourusername/memu-rb. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the MemuRb project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](CODE_OF_CONDUCT.md). 