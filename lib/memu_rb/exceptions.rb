# frozen_string_literal: true

module MemuRb
  # Base exception for MemU SDK
  class MemuSDKException < StandardError
    def initialize(message)
      super(message)
    end
  end

  # Exception for API-related errors
  class MemuAPIException < MemuSDKException
    attr_reader :status_code, :response_data

    def initialize(message, status_code = nil, response_data = nil)
      super(message)
      @status_code = status_code
      @response_data = response_data
    end
  end

  # Exception for validation errors
  class MemuValidationException < MemuAPIException
    def initialize(message, status_code = nil, response_data = nil)
      super(message, status_code, response_data)
    end
  end

  # Exception for authentication errors
  class MemuAuthenticationException < MemuAPIException
    def initialize(message, status_code = nil, response_data = nil)
      super(message, status_code, response_data)
    end
  end

  # Exception for connection errors
  class MemuConnectionException < MemuSDKException
    def initialize(message)
      super(message)
    end
  end
end 