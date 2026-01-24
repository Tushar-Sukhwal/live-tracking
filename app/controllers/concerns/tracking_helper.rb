# get_customer_coords_from_tracking_id
# get_delivery_boy_coords_from_tracking_id
# set_delivery_boy_coords_using_tracking_id
# get_tracking_id_from_delivery_boy_api_key
# get_tracking_status_from_tracking_id
module TrackingHelper
  # returns hashset
  # {
  #   "customer_lat" => 12.77883,
  #   "customer_long" => 77.43422
  # }
  def get_customer_coords_from_tracking_id(tracking_id)
    return nil if tracking_id.nil?

    key = "tracking:customer_coords:#{tracking_id}"
    data = REDIS.hgetall(key)

    unless data.empty?
      return {
        "customer_lat" => data["customer_lat"].to_f,
        "customer_long" => data["cusomter_lat"].to_f
      }
    end

    order = Order.find_by(tracking_id: tracking_id)

    return nil if order.nil?

    # TODO implement a helper class just to set and get redis values with error logging
    # def redis_hgetall_safe(key)
    #   REDIS.hgetall(key)
    # rescue Redis::BaseError => e
    #   Rails.logger.error("[REDIS READ FAILED] #{e.class} - #{e.message}")
    #   {}
    # end

    REDIS.hset(
      key,
      "customer_lat", order.customer_lat,
      "customer_long", order.customer_long
    )

    {
      "customer_lat" => order.customer_lat,
      "customer_long" => order.customer_long
    }
  end

  def get_delivery_boy_coords_from_tracking_id(tracking_id)
    return nil if tracking_id.nil?

    key = "tracking:delivery_boy_coords:#{tracking_id}"

    data = REDIS.hgetall(key)

    unless data.empty?
      {
        "delivery_boy_lat" => data["delivery_boy_lat"].to_f,
        "delivery_boy_long" => data["delivery_boy_long"].to_f
      }
    end
    nil
  end
end
