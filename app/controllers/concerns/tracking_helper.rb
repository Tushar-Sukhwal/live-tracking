require "net/http" # https://ruby-doc.org/stdlib-2.7.0/libdoc/net/http/rdoc/Net/HTTP.html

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

  def set_delivery_boy_coords_using_tracking_id?(tracking_id, delivery_boy_lat, delivery_boy_long)
      return false if tracking_id.nil? or delivery_boy_lat.nil? or delivery_boy_long.nil?

      key = "tracking:delivery_boy_coords:#{tracking_id}"

      REDIS.hset(
        key,
        "delivery_boy_lat", delivery_boy_lat,
        "delivery_boy_long", delivery_boy_long
      )
      true
  end

  def get_tracking_id_from_delivery_boy_api_key(delivery_boy_api_key)
    return nil if delivery_boy_api_key.nil?

    key = "tracking:tracking_id:#{delivery_boy_api_key}"

    data = REDIS.get(key)
    return data unless data.empty?

    # TODO make index on api_key
    api_key_object = DeliveryBoyApiKey.find_by(api_key: delivery_boy_api_key)

    return nil if api_key_object.nil?

    REDIS.set(key, api_key_object.tracking_id)
    api_key_object.tracking_id
  end

  def get_tracking_status_from_tracking_id(tracking_id)
    return nil if tracking_id.nil?

    key = "tracking:tracking_status:#{tracking_id}"

    data = REDIS.get(key)
    return data unless data.empty?

    order = Order.find_by(tracking_id: tracking_id)
    return nil if order.nil?

    REDIS.set(key, order.tracking_status)
    order.tracking_status
  end

  def get_path_data_from_osrm(delivery_boy_coords, customer_coords)
    nil if delivery_boy_coords.nil? or customer_coords.nil?

    start_long = delivery_boy_coords["delivery_boy_long"]
    start_lat = delivery_boy_coords["delivery_boy_lat"]
    end_long = customer_coords["customer_long"]
    end_lat = customer_coords["customer_lat"]

    uri = URI(
      "https://router.project-osrm.org/route/v1/driving/" \
      "#{start_long},#{start_lat};#{end_long},#{end_lat}" \
      "?overview=full&geometries=polyline"
    )
    # TODO add appropriate timeouts here because osrm can take long time
    response = Net::HTTP.get_response(uri)

    unless response.is_a?(NET::HTTP)
      # TODO log here when you get the logger object
      reutrn nil
    end

    data = JSON.parse(response.body)
    route = data["routes"][0]
    # Improvement -> use dig here
    {
      "distance_meters" => route["distance"],
      "duration_seconds" => route["duration"],
      "geometry" => route["geometry"]
    }
  end

  def get_path_from_redis(tracking_id)
    key = "tracking:path:#{tracking_id}"

    data = REDIS.hgetall(key)

    return {} if data.empty?

    {
      "geometry" => data["geometry"],
      "distance_meters" => data["distance_meters"].to_f,
      "duration_seconds" => data["duration_seconds"].to_f
    }
  end

  # path hash
  def set_path_in_redis(tracking, path)
    key = "tracking:path:#{tracking_id}"

    REDIS.hset(
      key,
      "geometry", path["geometry"],
      "distance_meters", path["distance_meters"],
      "duration_seconds", path["duration_seconds"]
    )
  end
end
