local AreaTest = {}

function AreaTest.IsPointInRect(rect: Rect, vector): boolean
	local min, max = rect.Min, rect.Max
	return vector.X >= min.X and vector.Y >= min.Y and vector.X <= max.X and vector.Y <= max.Y
end

return AreaTest