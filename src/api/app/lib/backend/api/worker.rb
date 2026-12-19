module Backend
  module Api
    class Worker
      # Class that connect to endpoints related to the workers
      extend Backend::ConnectionHelper

      # Returns the worker status
      # @return [String]
      def self.status
        http_get('/build/_workerstatus')
      end

      # Returns the capabilities of a single worker, e.g. "x86_64:build33:1"
      # @return [String]
      def self.capability(worker_id)
        http_get(['/worker/:worker', worker_id])
      end

      # Returns the workers which can build given constraints filters
      # @return [String]
      def self.check_constraints(params, constraints_filters)
        http_post('/worker', params: params, defaults: { cmd: :checkconstraints }, accepted: %i[project package repository arch], data: constraints_filters)
      end
    end
  end
end
