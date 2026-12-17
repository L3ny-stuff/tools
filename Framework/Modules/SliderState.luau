local Slider = {}

-- Quantize from the lower endpoint. Strip floating point artifacts before
-- passing a value to a callback or serializing it.
function Slider.snap(n, minimum, maximum, step)
	-- Preserve the original integer grid when no explicit step is supplied.
	if not step then return math.clamp(math.round(n), minimum, maximum) end
	if n <= minimum then return minimum end
	if n >= maximum then return maximum end
	local snapped = minimum + math.round((n - minimum)/step)*step
	-- The last interval can be shorter than step. Pick its nearest endpoint.
	if maximum - n < math.abs(n - snapped) then return maximum end
	return math.clamp(tonumber(string.format("%.12g", snapped)), minimum, maximum)
end

return Slider
