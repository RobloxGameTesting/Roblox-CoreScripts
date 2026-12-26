local TextOverlayPreviewGestureUtils = {}

function TextOverlayPreviewGestureUtils.getTouchLineAngleDegrees(list): number?
	if #list < 2 then
		return nil
	end

	local vector = list[2] - list[1]
	return math.deg(math.atan2(vector.Y, vector.X))
end

function TextOverlayPreviewGestureUtils.getTouchRotationStepDegrees(a: number, b: number): number
	return (b - a + 90) % 180 - 90
end

function TextOverlayPreviewGestureUtils.touchGestureStartsOnOverlay(list, vector: Vector2, vector_2: Vector2): boolean
	if #list < 2 then
		return false
	end

	local midpoint = (list[1] + list[2]) / 2
	return midpoint.X >= vector.X - 64
		and midpoint.X <= vector.X + vector_2.X + 64
		and midpoint.Y >= vector.Y - 64
		and midpoint.Y <= vector.Y + vector_2.Y + 64
end

return TextOverlayPreviewGestureUtils