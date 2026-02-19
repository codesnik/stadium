class ImagesController < ApplicationController
  def show
    image = Image.find_by!(key: params[:key])

    parsed_filters = parse_filters(params[:filters])
    redirect_to url_for(image.original.variant(parsed_filters).processed)
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def original
    image = Image.find_by!(key: params[:key])
    redirect_to url_for(image.original)
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end


  private

  VALID_FILTERS = %i[background format width]
  VALID_FORMATS = [ "jpeg", "png", "webp", "avif", "gif", "tiff" ]

  # TODO make a Filter ActiveModel with normal validations
  # TODO add background support
  def parse_filters(filters)
    filters = filters.split(",").map { |pair| pair.split("=") }.filter { |k, _v| VALID_FILTERS.include?(k) }.to_h
    filters["width"] = filter["width"].to_i if filters["width"]
    filters.delete("format") unless VALID_FORMATS.include?(filters["format"])

    parsed = {}
    parsed[:resize_to_width] = [ filters["width"], nil ] if filters["width"]
    parsed[:format] = filters["format"] if filters["format"]
    parsed
  end
end
