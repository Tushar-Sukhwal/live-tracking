module TrackingStatus
  extend self

  ORDER_STATUS_CODES = {
    "INITIALISED" => "order is initiliased but traking is not yet started", #  false
    "OUT_FOR_DELIVERY" => "the order is out for delivery", #  true
    "CANCELLED" => "order is cancelled, no tracking available, please contact the support team", #  false
    "DELIVERED" => "order is deliverd so tracking will not be availabe" #  false
  }.freeze()

  TRACKING_STATUS_CODES = {
    "STARTED" => "tracking is stated", # true
    "FINISHED" => "tracking is finised", # false
    "STALE" => "tracking is still on but the data is stale" # true
  }.freeze()

  def should_send_tracking_data?(order_status, tracking_status)
    order = order_status == "OUT_FOR_DELIVERY" ? true : false
    tracking = tracking_status == "FINISHED" ? false : true

    order && tracking
  end
end
