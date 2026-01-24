class Api::V1::TrackingController < ApplicationController
  def get_path
    render json: { message: "please provide a tracking id" }, status: 409 if params[:tracking_id].nil?
  end
end
