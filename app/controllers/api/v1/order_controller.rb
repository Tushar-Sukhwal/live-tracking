class Api::V1::OrderController < ApplicationController
  def register
    if params[:customer_lat].nil? or params[:customer_long].nil? or params[:company_id].nil? or params[:outlet_lat].nil? or params[:outlet_long].nil? or params[:order_status].nil? or params[:order_id].nil?
      return render json: { message: "All fields are not present" }, status: :unprocessable_entity
    end
    tracking_status =
      if params[:order_status] == "OUT_FOR_DELIVERY"
        "STARTED"
      else
        "WAITING"
      end


    order = nil
    delivery_boy_api_key = nil

    begin # transaction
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
      tracking_url: "http://localhost:4000/tracking?tracking_id=#{order.tracking_id}", # fetch base_url from env
      delivery_boy_api_key: delivery_boy_api_key.api_key
    }, status: :ok

    rescue ActiveRecord::RecordInvalid => e
      render json: {
        message: "error in registering order",
        error: e.record.errors.full_messages
      }, status: :internal_server_error
    end
  end

  def update
    if params[:tracking_id].nil? or params[:order_status].nil?
      return render json: { message: "please send all params" }, status: :unprocessable_entity
    end

    unless is_company_api_key_valid?(params[:api_key])
      return render json: {
        message: "invalid api key"
      }, status: :unauthorized
    end

    order = Order.find_by(tracking_id: params[:tracking_id])

    if order.nil?
      return render json: { message: "no order found" }, status: :unprocessable_entity
    end

    if [ "FINISHED", "TERMINATED" ].include?(order.tracking_status)
      return render json: {
        message: "tracking is finished, cannot update the status",
        tracking_status: order.tracking_status
      }, status: :ok # QUESTION -> what should be the status here
    end


    return render json: { message: "cannot update to initialised again" }, status: :ok if [ "INITIALISED" ].include?(params[:order_status])

    if [ "OUT_FOR_DELIVERY" ].include?(params[:order_status])
      # TODO mark the tracking_status as stated
    end

    if [ "CANCELLED", "DELIVERED" ].include?(params[:order_status])
      # TODO makr the tracking_status as finished
    end
    # TODO refresh all caches
    if order.update(order_status: params[:order_status])
      render json: { message: "Order modified successfully" }, status: :ok
    else
      render json: { message: "Error while updating the order, please try again" }, status: :internal_server_error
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

  def is_company_api_key_valid?(company_api_key)
    api_key = CompanyApiKey.find_by(api_key: company_api_key)

    !api_key.nil?
  end
end
