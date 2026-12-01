# frozen_string_literal: true

module FatZebra
  ##
  # == FatZebra \API \Resource
  #
  # Define the API requests methods
  class APIResource < FatZebraObject
    include APIHelper

    class << self

      def base_path
        "#{configurations.api_version}/"
      end

      ##
      # Send a request to the API
      #
      # @param [Symbol] method for the request
      # @param [String] endpoint for the request
      # @param [Hash] options
      # @param [Hash] Payload
      #
      # @return [Hash] response
      # @raise [FatZebra::RequestError] if the request is invalid
      # rubocop:disable-next Metrics/AbcSize
      def request(method, path, payload = {}, options = {})
        if configurations.test_mode
          payload.delete('test')
          payload[:test] = true
        end
        payload        = Util.format_dates_in_hash(payload)
        url_params     = Util.encode_parameters(payload) if method == :get
        uri            = build_endpoint_url(configurations.gateway, path, url_params, http_secure: configurations.http_secure)

        request_options = Util.compact(
          method: method,
          url: uri.to_s,
          payload: payload,
          proxy: configurations.proxy,
          use_ssl: configurations.http_secure
        ).merge(authentication).merge(default_headers).merge(configurations.global_options).merge(options)

        Request.execute(request_options).body
      rescue FatZebra::RequestError => e
        return e.http_body if e.http_status == 422

        raise
      end

      private

      def ssl_options
        return {} unless configurations.http_secure

        {
          verify_mode: OpenSSL::SSL::VERIFY_PEER
        }
      end

      def authentication
        {
          basic_auth: {
            user: configurations.username,
            password: configurations.token
          }
        }
      end

      def configurations
        FatZebra.configurations
      end

    end
  end
end
