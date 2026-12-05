module EnvHelpers
  # Re-stubbing `allow(ENV).to receive(:fetch).and_call_original` (or `:[]`)
  # on every call replaces the default implementation each time, which drops
  # the `.with(key, ...)` constraint registered by an earlier stub_env call
  # for a different key in the same example. Only arm the catch-all default
  # once per example so multiple stub_env(key, value) calls compose instead
  # of clobbering each other.
  def stub_env(key, value)
    unless @env_helpers_defaults_armed
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:fetch).and_call_original
      @env_helpers_defaults_armed = true
    end
    allow(ENV).to receive(:[]).with(key).and_return(value)
    allow(ENV).to receive(:fetch).with(key, anything).and_return(value) if value
    allow(ENV).to receive(:fetch).with(key).and_return(value) if value
  end
end

RSpec.configure do |config|
  config.include EnvHelpers
end
