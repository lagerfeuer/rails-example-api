require "test_helper"

class RequestQueueTimeTest < ActiveSupport::TestCase
  NOW = 1_765_000_000.5

  test "parses Thruster's t=<milliseconds>" do
    assert_in_delta 0.25, RequestQueueTime.queue_time("t=1765000000250", now: NOW), 1e-6
  end

  test "parses seconds and microseconds" do
    assert_in_delta 0.5, RequestQueueTime.queue_time("t=1765000000.000", now: NOW), 1e-6
    assert_in_delta 0.1, RequestQueueTime.queue_time("1765000000400000", now: NOW), 1e-6
  end

  test "clamps clock skew to zero" do
    assert_equal 0.0, RequestQueueTime.queue_time("t=1765000001000", now: NOW)
  end

  test "ignores missing or malformed headers" do
    assert_nil RequestQueueTime.queue_time(nil, now: NOW)
    assert_nil RequestQueueTime.queue_time("t=abc", now: NOW)
    assert_nil RequestQueueTime.queue_time("t=42", now: NOW)
  end

  test "reports the queue time and calls the app" do
    measured = []
    app = RequestQueueTime.new(->(_env) { [ 200, {}, [ "ok" ] ] }) { |s| measured << s }
    start = ((Time.now.to_f - 0.2) * 1000).to_i

    assert_equal 200, app.call("HTTP_X_REQUEST_START" => "t=#{start}").first
    assert_equal 1, measured.size
    assert_in_delta 0.2, measured.first, 0.05
  end
end

class RequestQueueTimeIntegrationTest < ActionDispatch::IntegrationTest
  test "records the metric for requests with X-Request-Start" do
    get rails_health_check_url, headers: { "X-Request-Start" => "t=#{((Time.now.to_f - 0.1) * 1000).to_i}" }

    assert_response :success
    queue_time = Yabeda::TestAdapter.instance.histograms[Yabeda.rails.request_queue_time][{}]
    assert_in_delta 0.1, queue_time, 0.05
  end
end
