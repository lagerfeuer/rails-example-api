class IoController < ApplicationController
  def index
    sleep(params[:ms].to_f / 1000.0)
    render json: { status: "ok" }
  end
end
