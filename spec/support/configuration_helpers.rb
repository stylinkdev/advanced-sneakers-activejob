# frozen_string_literal: true

RSpec.configure do |config|
  # This tag temporarily sets requested configuration and restores previuos values after test run
  config.around :each, :with_config do |ex|
    cfg = AdvancedSneakersActiveJob.config
    was = {}

    ex.metadata.fetch(:with_config).each do |key, value|
      was[key] = cfg.instance_variable_get(:"@#{key}")
      cfg.send(:"#{key}=", value)
    end

    ex.run

    was.each { |key, value| cfg.send(:"#{key}=", value) }
  end
end
