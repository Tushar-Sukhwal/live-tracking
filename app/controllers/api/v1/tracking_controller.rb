class Api::V1::TrackingController < ApplicationController
  # get the path data (customer will call this)
  def get_path
    render json: { message: "please provide a tracking id" }, status: 409 if params[:tracking_id].nil?

    redis_path = get_path_from_redis(params[:tracking_id])

    unless redis_path.empty?
      return render json: {
        message: "ye lo path data",
        path: redis_path
      }, status: :ok
    end

    delivery_boy_coords = get_delivery_boy_coords_from_tracking_id(params[:tracking_id])
    if delivery_boy_coords.nil?
      return render json: {
        message: "cannot find delivery boy coords"
      }, status: :bad_request
    end

    customer_coords = get_customer_coords_from_tracking_id(params[:tracking_id])
    if customer_coords.nil?
      return render json: {
        message: "Internal server error please try again"
      }, status: :internal_server_error
    end


    path = get_path_data_from_osrm(delivery_boy_coords, customer_coords)
    set_path_in_redis(params[:tracking_id], path)

    if path.nil?
      render json: {
        message: "error fetching data from osrm, please try again"
      }, status: :internal_server_error
    end
    render json: {
      message: "ye lo path data",
      path: path
    }, status: :ok
  end

  # update the delivery boy coords
  # send api_key in body (not in params)
  def update
    if params[:api_key].nil? or params[:delivery_boy_lat].nil? or params[:delivery_boy_long].nil?
      render json: {
        message: "please send all fields"
      }, status: :bad_request
    end

    tracking_id = get_tracking_id_from_delivery_boy_api_key(params[:api_key])
    if tracking_id.nil?
      render json: {
        message: "invalid api key"
      }, status: :bad_request
    end

    if set_delivery_boy_coords_using_tracking_id?(tracking_id, params[:delivery_boy_lat], params[:delivery_boy_long])
      render json: {
        message: "location updated succesfully"
      }, status: :ok
    end
    render json: {
      message: "failed to update location"
    }, status: :internal_server_error
  end
end
