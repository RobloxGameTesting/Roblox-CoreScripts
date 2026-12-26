local TooltipOrientation = require(script.Parent.Enum.TooltipOrientation)

return function(xOffset, yOffset, updatedOrientation, vector, vector_2, vector_3, vector_4)
	local v = {}

	local vector_5 = vector + vector_2 * 0.5
	local vector_6 = vector + vector_2
	local xOffset2, yOffset2, xOffset3, yOffset3
	local xOffset4 = 0
	local yOffset4 = 0

	if updatedOrientation == TooltipOrientation.Bottom or updatedOrientation == TooltipOrientation.Top then
		if not vector_4 and yOffset + 8 + 12 > vector_3.Y - vector_6.Y then
			updatedOrientation = TooltipOrientation.Top
		end

		local max = vector_3.X - 12 - xOffset
		xOffset2 = math.clamp(vector_5.X - xOffset * 0.5, 12, max)

		xOffset3 = xOffset2 - vector.X

		local max2 = xOffset - 12 - 16

		if xOffset < 40 then
			v.caretPosition = UDim2.fromScale(0.5, 0)
		elseif vector_4 then
			local value = vector_2.X * 0.5 + math.abs(vector_2.X * vector_4.X.Scale + vector_4.X.Offset)
			local xOffset5 = math.clamp(value, 12, max2)
			v.caretPosition = UDim2.fromOffset(xOffset5, 0)
		elseif vector_5.X - xOffset * 0.5 >= 12 and vector_5.X + xOffset * 0.5 <= vector_3.X - 12 then
			v.caretPosition = UDim2.fromScale(0.5, 0)
		else
			local xOffset5 = math.clamp(vector_5.X - xOffset2, 12, max2)
			v.caretPosition = UDim2.fromOffset(xOffset5, 0)
		end

		v.caretFrameSize = UDim2.fromOffset(xOffset, 8)
		v.caretImageSize = UDim2.fromOffset(16, 8)
		v.caretAnchorPoint = Vector2.new(0.5, 0)
		v.fillDirection = Enum.FillDirection.Vertical

		if updatedOrientation == TooltipOrientation.Bottom then
			yOffset2 = vector.Y + vector_2.Y
			yOffset3 = vector_2.Y
			v.caretLayoutOrder = 1
			v.contentLayoutOrder = 2
			yOffset4 = 4
		else
			yOffset2 = vector.Y - yOffset - 8
			yOffset3 = -(yOffset + 8)
			v.caretLayoutOrder = 2
			v.contentLayoutOrder = 1
			yOffset4 = -4
		end
	else
		local max = vector_3.Y - 12 - yOffset
		yOffset2 = math.clamp(vector_5.Y - yOffset * 0.5, 12, max)
		yOffset3 = yOffset2 - vector.Y

		local max2 = yOffset - 12 - 16
		if vector_4 then
			local value = vector_2.Y * 0.5 + math.abs(vector_2.Y * vector_4.Y.Scale + vector_4.Y.Offset)
			local yOffset5 = math.clamp(value, 12, max2)
			v.caretPosition = UDim2.fromOffset(0, yOffset5)
		elseif vector_5.Y - yOffset * 0.5 >= 12 and vector_5.Y + yOffset * 0.5 <= vector_3.Y - 12 or yOffset <= 40 then
			v.caretPosition = UDim2.fromScale(0, 0.5)
		else
			local max3 = yOffset - 12 - 16
			local yOffset5 = math.clamp(vector_5.Y - yOffset2, 12, max3)
			v.caretPosition = UDim2.fromOffset(0, yOffset5)
		end

		v.caretFrameSize = UDim2.fromOffset(8, yOffset)
		v.caretImageSize = UDim2.fromOffset(8, 16)
		v.caretAnchorPoint = Vector2.new(0, 0.5)
		v.fillDirection = Enum.FillDirection.Horizontal

		if updatedOrientation == TooltipOrientation.Right then
			xOffset2 = vector_6.X
			xOffset3 = vector_2.X
			v.caretLayoutOrder = 1
			v.contentLayoutOrder = 2
			xOffset4 = 4
		else
			xOffset2 = vector.X - xOffset - 8
			xOffset3 = -(xOffset - 8)
			v.caretLayoutOrder = 2
			v.contentLayoutOrder = 1
			xOffset4 = -4
		end
	end

	v.absolutePosition = UDim2.fromOffset(xOffset2, yOffset2)
	v.position = UDim2.fromOffset(xOffset3, yOffset3)
	v.animatedDistance = UDim2.fromOffset(xOffset4, yOffset4)
	v.updatedOrientation = updatedOrientation
	return v
end