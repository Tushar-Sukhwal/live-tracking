# THINGS I USED 

 ```ruby
 rails new live_tracking_no_ai --api --database=postgresql
 ```


 ```ruby 
  rescue Redis::BaseError => e
    Rails.logger.error("[REDIS WRITE FAILED] #{e.class} - #{e.message}")
  ```


  - redis returns empty value instead of nil which can be check using .empty?

- ```SecureRandom.alphanumeric(6).upcase```

```ruby
uri = URI(url) 
response = Net::HTTP.get_response(uri)
unless response.is_a?(NET::HTTP)
  return nil
end
data = JSON.parse(response.body)
```


- extend self -> is a shortcut to make all methods in a module callable directly on the module.
- include -> module can be included in a class to make its methods available as instance methods.
- extend -> module can be extended in a class to make its methods available as class methods.
- prepend -> module can be prepended in a class to make its methods available as instance methods. (similar to include but the methods are added to the beginning of the method chain)

-> you should not put some method in utils if it can access the model direclty or has something to do with business logic. 


- find_by -> returns nil if no record is found.
- find -> returns an error if no record is found.

- dig -> returns the value of the key if it exists, otherwise returns nil. better because does not raise an error.

```ruby
begin
  ActiveRecord::Base.transaction do
    # code 
  end
rescue ActiveRecord::RecordInvalid => e
  # code to handle the error
end
```

- .save! -> will raise error if the record is not valid. same for create!, update!, destroy! 
- .save -> will return false if the record is not valid. same for create, update, destroy


- .pluck -> returns an array of values from the column, better than map because it is more efficient(does not instantiate the objects
- .freeze -> makes the object immutable


TODO List 
- [ ] creating looging object for errors and logging in a separate file
- [ ] add validation to the model 
- [ ] add relations to the model
- [ ] add resuce blocks for errors
- [ ] start working on ops api 
- [ ] implement a helper class just to set and get redis values with error logging


Stuff to take care of 
- return before render json when returning early