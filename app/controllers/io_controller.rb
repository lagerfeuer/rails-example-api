class IoController < ApplicationController
  def index
    sleep(params[:ms].to_f / 1000.0)
    head :no_content
  end
end
