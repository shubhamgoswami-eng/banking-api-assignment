class User < ApplicationRecord
  has_secure_password :pin

  validates :name,  presence: true
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP, message: "is not a valid email" }
  validates :balance, numericality: { greater_than_or_equal_to: 0 }

  before_save :downcase_email

  # Verify a plain-text PIN against the stored digest
  def authenticate_pin(plain_pin)
    BCrypt::Password.new(pin_digest).is_password?(plain_pin.to_s)
  end

  private

  def downcase_email
    self.email = email.downcase
  end
end
