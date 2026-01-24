class Api::V1::OrderController < ApplicationController
  def register
    # check if all params are present
    if params[:customter_lat].nil? or params[:customter_long].nil or params[:company_id].nil? or params[:tracking_id].nil? or params[:outlet_lat].nil? or params[:outlet_long].nil? or params[:order_status].nil?
      render json: { message: "All fields are not present" }, status: 409

    tracking_status =
      if params[:order_status] = "OUT_FOR_DELIVERY"
        "STARTED"
      else
        "WAITING"
      end


    Order.new(
      customter_lat: params[:customter_lat],
      customer_long: params[:customer_long],
      tracking_status: tracking_status,
      
    )
    end
  end
end
