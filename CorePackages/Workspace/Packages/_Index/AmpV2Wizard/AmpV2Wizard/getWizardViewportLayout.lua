local function getWizardViewportLayout(rect: Rect, rect2: Rect, data)
	local vector = rect2.Min + Vector2.new(data.left, data.top)
	local vector_2 = rect2.Max - Vector2.new(data.right, data.bottom)
	local vector_3 = rect.Max - rect.Min
	local dx = math.clamp(vector.X - rect.Min.X, 0, vector_3.X)
	local dy = math.clamp(vector.Y - rect.Min.Y, 0, vector_3.Y)
	local dx2 = math.clamp(rect.Max.X - vector_2.X, 0, vector_3.X - dx)
	local dy2 = math.clamp(rect.Max.Y - vector_2.Y, 0, vector_3.Y - dy)
	local dx3 = if rect.Min.X <= vector.X then math.max(0, rect.Min.X - rect2.Min.X) else 0
	local dy3 = if rect.Min.Y <= vector.Y then math.max(0, rect.Min.Y - rect2.Min.Y) else 0
	local dx4 = if rect.Max.X >= vector_2.X then math.max(0, rect2.Max.X - rect.Max.X) else 0
	local dy4 = if rect.Max.Y >= vector_2.Y then math.max(0, rect2.Max.Y - rect.Max.Y) else 0

	return {
		contentPosition = UDim2.fromOffset(dx, dy),
		contentSize = UDim2.new(1, -dx - dx2, 1, -dy - dy2),
		backgroundPosition = UDim2.fromOffset(-dx3, -dy3),
		backgroundSize = UDim2.new(1, dx3 + dx4, 1, dy3 + dy4),
	}
end

return getWizardViewportLayout