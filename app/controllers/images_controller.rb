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
  HEX_REGEX = /^#([\da-f]{2})([\da-f]{2})([\da-f]{2})$/

  # TODO make a Filter ActiveModel with normal validations
  # TODO add background support
  def parse_filters(filters)
    filters = filters.split(",").map { |pair| pair.split("=") }.filter { |k, _v| VALID_FILTERS.include?(k) }.to_h
    filters["width"] = filter["width"].to_i if filters["width"]
    filters.delete("format") unless VALID_FORMATS.include?(filters["format"])
    filters.delete("background") unless filters["background"]&.match(HEX_REGEX)

    parsed = {}
    parsed[:resize_to_width] = [ filters["width"], nil ] if filters["width"]
    parsed[:format] = filters["format"] if filters["format"]
    parsed[:saver] = { background: filters["background"].match(HEX_REGEX).captures.map { |n| n.to_i(16) }, flatten: true } if filters["background"]

    # FIX THAT
    # parsed[:saver] = {background: [1, 100, 255], flatten: true}
    parsed
  end
end
