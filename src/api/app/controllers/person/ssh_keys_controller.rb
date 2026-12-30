module Person
  class SshKeysController < ApplicationController
    rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

    before_action :set_user
    before_action :require_password_or_session_auth, only: %i[create update delete]
    after_action :verify_authorized
    after_action :verify_policy_scoped, only: [:index]

    # GET /person/<login>/ssh_keys
    def index
      @list = policy_scope(UserSshKey)
      authorize UserSshKey.new(user: @user), :index?
    end

    # POST /person/<login>/ssh_keys
    def create
      @ssh_key = @user.user_ssh_keys.new(title: params[:title], public_key: params[:public_key])
      authorize @ssh_key

      return if @ssh_key.save

      render_error status: 400,
                   errorcode: 'invalid_ssh_key',
                   message: "Failed to create SSH key: #{@ssh_key.errors.full_messages.to_sentence}."
    end

    # PUT /person/<login>/ssh_keys/<id>
    def update
      @ssh_key = @user.user_ssh_keys.find(params.expect(:id))
      authorize @ssh_key

      if @ssh_key.update(title: params[:title])
        render_ok
      else
        render_error status: 400, errorcode: 'invalid_ssh_key', message: @ssh_key.errors.full_messages.to_sentence
      end
    end

    # DELETE /person/<login>/ssh_keys/<id>
    def delete
      @ssh_key = @user.user_ssh_keys.find(params.expect(:id))
      authorize @ssh_key, :destroy?

      @ssh_key.destroy
      render_ok
    end

    private

    def record_not_found(exception)
      render_error status: 404, message: "Couldn't find UserSshKey with 'id'=#{exception.id}"
    end

    def set_user
      @user = User.find_by(login: params[:login]) || User.find_nobody!
    end
  end
end
