class Api::V1::BaseController < ActionController::API
  before_action :authenticate_api_user!
  
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity

  private

  def authenticate_api_user!
    # Basit token authentication (production'da JWT kullanılmalı)
    token = request.headers['Authorization']&.split(' ')&.last
    
    @current_user = User.find_by(email: decode_token(token)) if token
    
    render json: { error: 'Unauthorized' }, status: :unauthorized unless @current_user
  end

  def current_user
    @current_user
  end

  def decode_token(token)
    # Basit implementation - production'da JWT kullanın
    Base64.decode64(token) rescue nil
  end

  def not_found
    render json: { error: 'Record not found' }, status: :not_found
  end

  def unprocessable_entity(exception)
    render json: { errors: exception.record.errors.full_messages }, 
           status: :unprocessable_entity
  end
end