class Api::V1::OrderController < ApplicationController
  def register
    # check if all params are present
    if params[:customter_lat].nil? or params[:customter_long].nil? or params[:company_id].nil? or params[:tracking_id].nil? or params[:outlet_lat].nil? or params[:outlet_long].nil? or params[:order_status].nil? or params[:order_id].nil?
      render json: { message: "All fields are not present" }, status: 409
    end
    tracking_status =
      if params[:order_status] = "OUT_FOR_DELIVERY"
        "STARTED"
      else
        "WAITING"
      end


    order = Order.new(
      customter_lat: params[:customter_lat],
      customer_long: params[:customer_long],
      tracking_status: tracking_status,
      comapny_id: params[:company_id],
      tracking_id: generate_tracking_id,
      order_id: params[:order_id],
      order_status: params[:order_status],
      outlet_lat: params[:outlet_lat],
      outlet_long: params[:outlet_long]
    )

    if order.save()
      render json: {
        message: "successfully created order",
        tracking_id: order.tracking_id,
        tracking_url: "http://localhost:4000/tracking?tracking_id=#{order.tracking_id}"
      }, status: 200
    else
      render json: {
        message: "error registering order",
        error: order.error.full_message
      }
    end
  end

  def update
    # check api key
    if params[:tracking_id].nil? or params[:order_status].nil?
      render json: { message: "please send all params" }, status: 409
    end

    order = Order.find_by(tracking_id: params[:tracking_id])

    if order.nil?
      render json: { message: "no order found" }, status: 404
    end

    # TODO update the tracking_status accordingly

    if order.update(order_status: params[:order_status])
      render json: { message: "Order modified successfully" }, status: 200
    else
      render json: { message: "Error while updating the order, please try again" }, status: 404
    end
  end


  private

  # FUTURE intergate this function in model.rb as a before_create method
  def generate_tracking_id
    # TODO create index on tracking_id
    while true
      date_part = Time.current.strftime("%d%m%y")
      random_part = SecureRandom.alphanumeric(6).upcase.gsub(/[0-9]/, ("A".."Z").to_a.sample)
      tracking_id = "TRK-#{date_part}-#{random_part}"
      break tracking_id unless Order.exists?(tracking_id: tracking_id)
    end
  end
end
