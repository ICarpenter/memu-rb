# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'MemuRb Exceptions' do
  describe MemuRb::MemuSDKException do
    it 'inherits from StandardError' do
      expect(described_class).to be < StandardError
    end

    it 'can be initialized with a message' do
      exception = described_class.new('Test error message')
      expect(exception.message).to eq('Test error message')
    end
  end

  describe MemuRb::MemuAPIException do
    it 'inherits from MemuSDKException' do
      expect(described_class).to be < MemuRb::MemuSDKException
    end

    it 'can be initialized with message only' do
      exception = described_class.new('API error message')
      expect(exception.message).to eq('API error message')
      expect(exception.status_code).to be_nil
      expect(exception.response_data).to be_nil
    end

    it 'can be initialized with message and status code' do
      exception = described_class.new('API error message', 500)
      expect(exception.message).to eq('API error message')
      expect(exception.status_code).to eq(500)
      expect(exception.response_data).to be_nil
    end

    it 'can be initialized with message, status code, and response data' do
      response_data = { error: 'details' }
      exception = described_class.new('API error message', 500, response_data)
      expect(exception.message).to eq('API error message')
      expect(exception.status_code).to eq(500)
      expect(exception.response_data).to eq(response_data)
    end

    it 'has readable status_code and response_data attributes' do
      exception = described_class.new('test', 404, { test: 'data' })
      expect(exception.status_code).to eq(404)
      expect(exception.response_data).to eq({ test: 'data' })
    end
  end

  describe MemuRb::MemuValidationException do
    it 'inherits from MemuAPIException' do
      expect(described_class).to be < MemuRb::MemuAPIException
    end

    it 'can be initialized with message only' do
      exception = described_class.new('Validation error message')
      expect(exception.message).to eq('Validation error message')
      expect(exception.status_code).to be_nil
      expect(exception.response_data).to be_nil
    end

    it 'can be initialized with message and status code' do
      exception = described_class.new('Validation error message', 422)
      expect(exception.message).to eq('Validation error message')
      expect(exception.status_code).to eq(422)
    end

    it 'can be initialized with message, status code, and response data' do
      response_data = { detail: [{ msg: 'field required' }] }
      exception = described_class.new('Validation error message', 422, response_data)
      expect(exception.message).to eq('Validation error message')
      expect(exception.status_code).to eq(422)
      expect(exception.response_data).to eq(response_data)
    end
  end

  describe MemuRb::MemuAuthenticationException do
    it 'inherits from MemuAPIException' do
      expect(described_class).to be < MemuRb::MemuAPIException
    end

    it 'can be initialized with message only' do
      exception = described_class.new('Authentication error message')
      expect(exception.message).to eq('Authentication error message')
      expect(exception.status_code).to be_nil
      expect(exception.response_data).to be_nil
    end

    it 'can be initialized with message and status code' do
      exception = described_class.new('Authentication error message', 401)
      expect(exception.message).to eq('Authentication error message')
      expect(exception.status_code).to eq(401)
    end

    it 'can be initialized with message, status code, and response data' do
      response_data = { error: 'invalid_token' }
      exception = described_class.new('Authentication error message', 401, response_data)
      expect(exception.message).to eq('Authentication error message')
      expect(exception.status_code).to eq(401)
      expect(exception.response_data).to eq(response_data)
    end
  end

  describe MemuRb::MemuConnectionException do
    it 'inherits from MemuSDKException' do
      expect(described_class).to be < MemuRb::MemuSDKException
    end

    it 'can be initialized with a message' do
      exception = described_class.new('Connection error message')
      expect(exception.message).to eq('Connection error message')
    end
  end

  describe 'exception hierarchy' do
    it 'maintains proper inheritance chain' do
      expect(MemuRb::MemuAPIException).to be < MemuRb::MemuSDKException
      expect(MemuRb::MemuValidationException).to be < MemuRb::MemuAPIException
      expect(MemuRb::MemuAuthenticationException).to be < MemuRb::MemuAPIException
      expect(MemuRb::MemuConnectionException).to be < MemuRb::MemuSDKException
    end
  end

  describe 'exception usage examples' do
    it 'can be raised and caught appropriately' do
      expect do
        raise MemuRb::MemuValidationException.new('Invalid input', 422, { field: 'required' })
      end.to raise_error(MemuRb::MemuValidationException, 'Invalid input')

      expect do
        raise MemuRb::MemuAuthenticationException.new('Invalid API key', 401)
      end.to raise_error(MemuRb::MemuAuthenticationException, 'Invalid API key')

      expect do
        raise MemuRb::MemuConnectionException.new('Network timeout')
      end.to raise_error(MemuRb::MemuConnectionException, 'Network timeout')
    end

    it 'can be rescued by parent exception classes' do
      begin
        raise MemuRb::MemuValidationException.new('Test error', 422)
      rescue MemuRb::MemuAPIException => e
        expect(e).to be_a(MemuRb::MemuValidationException)
        expect(e.status_code).to eq(422)
      end

      begin
        raise MemuRb::MemuAuthenticationException.new('Auth error', 401)
      rescue MemuRb::MemuSDKException => e
        expect(e).to be_a(MemuRb::MemuAuthenticationException)
        expect(e.message).to eq('Auth error')
      end
    end
  end
end 