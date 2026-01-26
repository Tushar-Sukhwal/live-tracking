class Api::V1::OrderController < ApplicationController
  def register
    # check if all params are present
    if params[:customer_lat].nil? or params[:customer_long].nil? or params[:company_id].nil? or params[:outlet_lat].nil? or params[:outlet_long].nil? or params[:order_status].nil? or params[:order_id].nil?
      return render json: { message: "All fields are not present" }, status: 422 # validation error
    end
    tracking_status =
      if params[:order_status] == "OUT_FOR_DELIVERY"
        "STARTED"
      else
        "WAITING"
      end


    # temp varibles just to access outside the transaction
    order = nil
    delivery_boy_api_key = nil

    begin
    # transaction

    # used create instead of new so that we dont have to do .save()
    # also create! will raise error whereas create will just return false
    ActiveRecord::Base.transaction do
      order = Order.create!(
        customer_lat: params[:customer_lat],
        customer_long: params[:customer_long],
        tracking_status: tracking_status,
        company_id: params[:company_id],
        tracking_id: generate_tracking_id,
        order_id: params[:order_id],
        order_status: params[:order_status],
        outlet_lat: params[:outlet_lat],
        outlet_long: params[:outlet_long],
      )
      delivery_boy_api_key = DeliveryBoyApiKey.create!(
        api_key: SecureRandom.uuid,
        is_active: true,
        tracking_id: order.tracking_id
      )
    end
    render json: {
      message: "successfully created order",
      tracking_id: order.tracking_id,
      tracking_url: "http://localhost:4000/tracking?tracking_id=#{order.tracking_id}",
      delivery_boy_api_key: delivery_boy_api_key.api_key
    }, status: 200

    rescue ActiveRecord::RecordInvalid => e
      # TODO log error
      render json: {
        message: "error in registering order",
        error: e.record.errors.full_messages
      }, status: 400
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
    date_part = Time.current.strftime("%d%m%y")

    loop do
      random_part = SecureRandom.alphanumeric(6).upcase
      tracking_id = "TRK-#{date_part}-#{random_part}"

      return tracking_id unless Order.exists?(tracking_id: tracking_id)
    end
  end
end
