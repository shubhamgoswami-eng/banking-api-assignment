class AuthController < ApplicationController
  # POST /login
  def login
    user = User.find_by(email: params[:email]&.downcase)

    if user.nil? || !user.authenticate_pin(params[:pin])
      render json: { error: "Invalid email or PIN" }, status: :unauthorized
      return
    end

    render json: {
      message: "Login successful",
      user: {
        id:      user.id,
        name:    user.name,
        email:   user.email,
        balance: user.balance.to_f
      }
    }, status: :ok
  rescue StandardError => e
    render json: { error: "An unexpected error occurred: #{e.message}" }, status: :internal_server_error
  end
end
