return function(object, count: number, list, color: Color3, p: number): buffer
	local r, g, b, remaining = color.R, color.G, color.B, 1 - p

	local buf = buffer.create(count * count * 4)
	local offset = 0
	for i = 1, count do
		for j = 1, count do
			local index = math.floor((j - 1) / count * #list) + 1
			local index2 = math.floor((i - 1) / count * #list) + 1
			local entry = list[index2][index]
			if entry > 0 then
				buffer.writeu8(buf, offset, r * 255)
				buffer.writeu8(buf, offset + 1, g * 255)
				buffer.writeu8(buf, offset + 2, b * 255)
				buffer.writeu8(buf, offset + 3, remaining * 255)
			else
				buffer.writeu8(buf, offset, 255)
				buffer.writeu8(buf, offset + 1, 255)
				buffer.writeu8(buf, offset + 2, 255)
				buffer.writeu8(buf, offset + 3, 0)
			end
			offset += 4
		end
	end

	local vector2 = Vector2.new(0, 0)
	local vector2_2 = Vector2.new(count, count)
	object:WritePixelsBuffer(vector2, vector2_2, buf)

	return buf
end