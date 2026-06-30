# frozen_string_literal: true

module AdvancedSneakersActiveJob
  # Advanced Sneakers adapter allows to patch Sneakers with custom configuration.
  # It is useful when already have Sneakers workers running and you want to run ActiveJob Sneakers process with another options.
  class Configuration
    DEFAULT_SNEAKERS_CONFIG = {
      exchange: 'activejob',
      handler: AdvancedSneakersActiveJob::Handler
    }.freeze

    attr_accessor :handle_unrouted_messages,  # create queue/binding and re-publish if message is unrouted
                  :activejob_workers_strategy, # [:include, :exclude, :only]
                  :delay_proc,                 # seconds
                  :delayed_queue_prefix,
                  :retry_delay_proc,           # seconds
                  :log_level,                  # debug logs are too noizy because of Bunny
                  :publish_connection

    def initialize
      @handle_unrouted_messages  = true
      @activejob_workers_strategy = :include
      @delay_proc                = ->(timestamp) { (timestamp - Time.now.to_f).round }
      @delayed_queue_prefix      = 'delayed'
      @retry_delay_proc          = ->(count) { AdvancedSneakersActiveJob::EXPONENTIAL_BACKOFF[count] }
      @log_level                 = :info
    end

    def republish_connection=(_)
      ActiveSupport::Deprecation.warn('Republish connection is not used for bunny-publisher v0.2+')
    end

    def sneakers
      custom_config = DEFAULT_SNEAKERS_CONFIG.deep_merge(@sneakers || {})

      if custom_config[:amqp].present? & custom_config[:vhost].nil?
        custom_config[:vhost] = AMQ::Settings.parse_amqp_url(custom_config[:amqp]).fetch(:vhost, '/')
      end

      Sneakers::CONFIG.to_hash.deep_merge(custom_config)
    end

    def sneakers=(custom)
      @sneakers = custom
    end

    def publisher_config
      sneakers.merge(publish_connection: publish_connection)
    end
  end
end
