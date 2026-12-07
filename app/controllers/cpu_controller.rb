class CpuController < ApplicationController
  def index
    t = Process.clock_gettime(Process::CLOCK_MONOTONIC) + params[:ms].to_f / 1000.0
    nil while Process.clock_gettime(Process::CLOCK_MONOTONIC) < t
    render json: { status: "ok" }
  end
end
