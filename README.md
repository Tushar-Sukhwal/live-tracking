# THINGS I USED 

 ```ruby
 rails new live_tracking_no_ai --api --database=postgresql
 ```


 ```ruby 
  rescue Redis::BaseError => e
    Rails.logger.error("[REDIS WRITE FAILED] #{e.class} - #{e.message}")
  ```


  - redis returns empty value instead of nil which can be check using .empty?