# frozen_string_literal: true

# Copyright The OpenTelemetry Authors
#
# SPDX-License-Identifier: Apache-2.0

module OpenTelemetry
  module Internal
    # @api private
    #
    # {ProxyLoggerProvider} is an implementation of {OpenTelemetry::Logs::LoggerProvider}.
    # It is the default global logger provider returned by OpenTelemetry.logger_provider.
    # It delegates to a "real" LoggerProvider after the global logger provider is registered.
    # It returns {ProxyLogger} instances until the delegate is installed.
    class ProxyLoggerProvider < Logs::LoggerProvider
      Key = Struct.new(:name, :version, :attributes)
      private_constant(:Key)
      # Returns a new {ProxyLoggerProvider} instance.
      #
      # @return [ProxyLoggerProvider]
      def initialize
        super

        @mutex = Mutex.new
        @registry = {}
        @delegate = nil
      end

      # Set the delegate logger provider. If this is called more than once, a warning will
      # be logged and superfluous calls will be ignored.
      #
      # @param [LoggerProvider] provider The logger provider to delegate to
      def delegate=(provider)
        unless @delegate.nil?
          OpenTelemetry.logger.warn 'Attempt to reset delegate in ProxyLoggerProvider ignored.'
          return
        end

        @mutex.synchronize do
          @delegate = provider
          @registry.each do |key, logger|
            logger.delegate = provider.logger(name: key.name, version: key.version, attributes: key.attributes)
          end
        end
      end

      # Returns a {Logger} instance.
      #
      # @param [String] name Instrumentation scope name
      # @param [optional String] version Instrumentation scope version
      # @param [optional Hash{String => String, Numeric, Boolean, Array<String, Numeric, Boolean>}] attributes
      #   Instrumentation scope attributes
      #
      # @return [Logger]
      def logger(name:, version: nil, attributes: nil)
        @mutex.synchronize do
          return @delegate.logger(name: name, version: version, attributes: attributes) unless @delegate.nil?

          @registry[Key.new(name, version, attributes)] ||= ProxyLogger.new
        end
      end
    end
  end
end
