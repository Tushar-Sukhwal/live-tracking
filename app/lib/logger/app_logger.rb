module AppLogger # QUESTION should we make this a class or module
  extend self

  def logger
    if @logger
      return @logger
    end
    # not using log_file = "log/app_logger.log"
    # because it is relative path and can be different for different machines
    log_file = Rails.root.join("log", "app_logger.log")
    @logger = Logger.new(log_file)
  end

  def warn(message, meta = {})
    data = { message: message, meta: meta }.to_json
    logger.warn(data)
  end
end
