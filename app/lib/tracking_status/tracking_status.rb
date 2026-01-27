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
    "STALE" => "tracking is still on but the data is stale", # true this code can be changed by updating the order
    "WAITING" => "order is in waiting state, tracking will start once when order status is updated", # false
    "TERMINATED" => "tracking terminated due to no updates" # false
  }.freeze()

  def should_send_tracking_data?(order_status, tracking_status)
    order = [ "OUT_FOR_DELIVERY" ].include?(order_status)
    tracking = [ "STARTED", "STALE" ].include?(tracking_status)
    order && tracking
  end
end


# cases 


# old_order_status == CANCELLED or DELIVERED      => no update
# tracking_status == FINISHED or TERMINATED       => no updates

# new_order_status == INITIALISED                 => cannot update to initialised again

# new_order_status == OUT_FOR_DELIVERY            => tracking_staus = STARTED

# new_order_status == CANCELLED or DELIVERED      => tracking_status = FINISHED

# new_order_status 