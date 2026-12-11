# Records how long a request waited before the app started working on it: the time
# between the X-Request-Start header (set by Thruster, or a proxy in front of it) and
# this middleware running. With Thruster that is mostly time spent in Puma's backlog
# waiting for a free thread.
#
# Accepts "t=<timestamp>" or a bare timestamp in seconds, milliseconds or
# microseconds (proxies differ: Thruster and Heroku send ms, nginx sends s.ms).
class RequestQueueTime
  # Anything earlier than this is not a plausible timestamp in seconds (2000-01-01).
  MIN_EPOCH_SECONDS = 946_684_800

  def initialize(app, &on_measure)
    @app = app
    @on_measure = on_measure
  end

  def call(env)
    if (queue_time = self.class.queue_time(env["HTTP_X_REQUEST_START"]))
      @on_measure.call(queue_time)
    end
    @app.call(env)
  end

  # Queue time in seconds, or nil when the header is missing or malformed.
  def self.queue_time(header, now: Time.now.to_f)
    started = parse(header) or return nil
    # Clock skew between the proxy and this process can produce small negatives.
    [ now - started, 0.0 ].max
  end

  def self.parse(header)
    value = header.to_s.delete_prefix("t=")
    return nil unless value.match?(/\A\d+(\.\d+)?\z/)

    timestamp = value.to_f
    # Divide down until it looks like seconds since the epoch (ms -> s, us -> s).
    timestamp /= 1000.0 while timestamp > MIN_EPOCH_SECONDS * 1000
    timestamp >= MIN_EPOCH_SECONDS ? timestamp : nil
  end
end
