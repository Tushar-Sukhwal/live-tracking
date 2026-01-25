class Api::V1::TrackingController < ApplicationController
  def get_path
    render json: { message: "please provide a tracking id" }, status: 409 if params[:tracking_id].nil?

    # TODO return cached path data if available

    delivery_boy_coords = get_delivery_boy_coords_from_tracking_id(params[:tracking_id])
    if delivery_boy_coords.nil?
      return render json: {
        message: "cannot find delivery boy coords"
      }, status: 400
    end

    customer_coords = get_customer_coords_from_tracking_id(params[:tracking_id])
    if customer_coords.nil?
      return render json: {
        message: "Internal server error please try again"
      }, status: 500
    end

    get_path_data_from_osrm(delivery_boy_coords, customer_coords)
    
    nil
  end
end
