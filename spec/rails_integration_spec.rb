# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe 'Rails Integration' do
  it 'loads without Rails' do
    expect { require 'oids_verifier' }.not_to raise_error
  end

  it 'has correct version' do
    expect(OidcVerifier::VERSION).to eq('0.0.1')
  end

  context 'when used in Rails environment' do
    before do
      # Simulate Rails environment
      allow(defined?(Rails)).to receive(:nil?).and_return(false) if defined?(Rails)
    end

    it 'works with Rails loaded' do
      expect { OidcVerifier }.not_to raise_error
    end
  end
end
