return function(vector2: Vector2?, p)
	vector2 = vector2 or Vector2.new(0, 0)
	assert(vector2, "")

	if p and p.screenSize then
		return p.screenSize
	end

	return vector2
end