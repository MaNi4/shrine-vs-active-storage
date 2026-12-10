# Shared create flow; subclasses only say which model they work with.
# Views not found in a subclass's folder fall back to app/views/posts.
class PostsController < ApplicationController
  def new
    @post = post_class.new
  end

  def create
    @post = post_class.new(post_params)

    if @post.save
      redirect_to @post
    else
      render :new, status: :unprocessable_content
    end
  end

  def show
    @post = post_class.find(params[:id])
  end

  private

  def post_params
    params.expect(post_class.model_name.param_key => %i[title document])
  end
end
