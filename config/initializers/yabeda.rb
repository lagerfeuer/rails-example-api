# App metrics, served by the yabeda-prometheus exporter that config/puma.rb starts.
Yabeda.configure do
  group :rails do
    histogram :request_queue_time,
      unit: :seconds,
      comment: "Time between X-Request-Start and the app picking up the request",
      buckets: [ 0.001, 0.0025, 0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10 ]
  end
end
