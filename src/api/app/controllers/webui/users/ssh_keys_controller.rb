class Webui::Users::SshKeysController < Webui::WebuiController
  before_action :require_login
  before_action :require_password_or_session_auth, only: %i[create update destroy]
  before_action :set_ssh_key, only: %i[edit update destroy]

  after_action :verify_authorized, only: %i[create update destroy]
  after_action :verify_policy_scoped, only: %i[index edit]

  def index
    @ssh_keys = policy_scope(UserSshKey).page(params[:page])
  end

  def new
    @ssh_key = User.session.user_ssh_keys.new
  end

  def edit; end

  def create
    @ssh_key = User.session.user_ssh_keys.new(ssh_key_params)

    authorize @ssh_key

    if @ssh_key.save
      flash[:success] = 'SSH key successfully created!'
      redirect_to ssh_keys_path
    else
      flash[:error] = "Failed to create SSH key: #{@ssh_key.errors.full_messages.to_sentence}."
      render :new
    end
  end

  def update
    authorize @ssh_key

    if @ssh_key.update(title: ssh_key_params[:title])
      flash[:success] = 'SSH key successfully updated'
    else
      flash[:error] = "Failed to update SSH key: #{@ssh_key.errors.full_messages.to_sentence}"
    end

    redirect_to ssh_keys_url
  end

  def destroy
    authorize @ssh_key

    if @ssh_key.destroy
      flash[:success] = 'SSH key was successfully deleted.'
    else
      flash[:error] = "Failed to delete SSH key: #{@ssh_key.errors.full_messages.to_sentence}"
    end
    redirect_to ssh_keys_url
  end

  private

  def set_ssh_key
    @ssh_key = policy_scope(UserSshKey).find(params.expect(:id))
  rescue ActiveRecord::RecordNotFound => e
    flash[:error] = e.message
    redirect_to ssh_keys_url
  end

  def ssh_key_params
    params.expect(user_ssh_key: %i[title public_key])
  end
end
