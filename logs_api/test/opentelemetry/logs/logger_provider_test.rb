# frozen_string_literal: true

# Copyright The OpenTelemetry Authors
#
# SPDX-License-Identifier: Apache-2.0

require 'test_helper'

describe OpenTelemetry::Logs::LoggerProvider do
  let(:logger_provider) { OpenTelemetry::Logs::LoggerProvider.new }
  let(:args) { { name: 'component', version: '1.0' } }
  let(:args2) { { name: 'component2', version: '1.0' } }

  describe '#logger' do
    it 'returns the same no-op logger' do
      assert_same(
        logger_provider.logger(**args),
        logger_provider.logger(**args2)
      )
    end

    it 'accepts attributes' do
      logger = logger_provider.logger(name: 'component', attributes: { 'key' => 'value' })

      assert_instance_of(OpenTelemetry::Logs::Logger, logger)
    end

    it 'treats nil attributes the same as no attributes' do
      assert_same(
        logger_provider.logger(name: 'component'),
        logger_provider.logger(name: 'component', attributes: nil)
      )
    end
  end
end
