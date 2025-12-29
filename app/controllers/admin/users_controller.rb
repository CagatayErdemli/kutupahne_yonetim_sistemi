# app/controllers/admin/users_controller.rb
class Admin::UsersController < ApplicationController
  before_action :require_admin!
  before_action :set_user, only: [:show, :edit, :update, :destroy]

  def index
    @users = User.order(created_at: :desc)
                 .page(params[:page])
                 .per(20)

    # Filtreleme
    if params[:role].present?
      @users = @users.where(role: params[:role])
    end

    if params[:with_penalty].present?
      @users = @users.with_penalty
    end

    if params[:search].present?
      @users = @users.where('name ILIKE ? OR email ILIKE ?', 
                           "%#{params[:search]}%", 
                           "%#{params[:search]}%")
    end
  end

  def show
    @loans = @user.loans.includes(:book).order(created_at: :desc).limit(10)
    @reviews = @user.reviews.includes(:book).order(created_at: :desc).limit(5)
    @active_loans = @user.loans.active.includes(:book)
  end

  def edit
  end

  def update
    if @user.update(user_params)
      redirect_to admin_user_path(@user), notice: 'Kullanıcı başarıyla güncellendi.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user.loans.active.any?
      redirect_to admin_users_path, alert: 'Aktif ödünç almış kullanıcı silinemez.'
    else
      @user.destroy
      redirect_to admin_users_path, notice: 'Kullanıcı başarıyla silindi.'
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:name, :email, :role, :penalty_points)
  end
end