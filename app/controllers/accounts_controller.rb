class AccountsController < ApplicationController
  before_action :authenticate_request

  # GET /accounts/balance
  def balance
    render json: {
      user:    @current_user.name,
      email:   @current_user.email,
      balance: @current_user.balance.to_f
    }, status: :ok
  rescue StandardError => e
    render json: { error: "An unexpected error occurred: #{e.message}" }, status: :internal_server_error
  end

  # POST /accounts/deposit
  def deposit
    amount = params[:amount].to_d

    if amount <= 0
      render json: { error: "Deposit amount must be a positive number" }, status: :unprocessable_entity
      return
    end

    ActiveRecord::Base.transaction do
      @current_user.lock!
      @current_user.balance += amount
      @current_user.save!
    end

    render json: {
      message:     "Deposit successful",
      deposited:   amount.to_f,
      new_balance: @current_user.balance.to_f
    }, status: :ok
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue StandardError => e
    render json: { error: "An unexpected error occurred: #{e.message}" }, status: :internal_server_error
  end

  private

  # Expects: Authorization: Bearer <email>:<pin>
  # Simple credential-per-request scheme (no session tokens required for this scope)
  def authenticate_request
    header = request.headers["Authorization"]

    unless header&.start_with?("Bearer ")
      render json: { error: "Authorization header missing or malformed. Expected: Bearer <email>:<pin>" },
             status: :unauthorized
      return
    end

    credentials = header.sub("Bearer ", "").strip
    email, pin  = credentials.split(":", 2)

    if email.blank? || pin.blank?
      render json: { error: "Authorization credentials malformed. Expected format: <email>:<pin>" },
             status: :unauthorized
      return
    end

    user = User.find_by(email: email.downcase)

    unless user && user.authenticate_pin(pin)
      render json: { error: "Invalid email or PIN" }, status: :unauthorized
      return
    end

    @current_user = user
  end
end
