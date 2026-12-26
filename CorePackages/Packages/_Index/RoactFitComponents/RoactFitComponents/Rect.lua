-- 4 of 4 functions are the same as in RoactFitComponents 2.1.1 (Roblox, MIT) and take their names from there

local Rect = {}

function Rect.rectangle(horizontal, vertical)
	return {
		top = vertical,
		bottom = vertical,
		left = horizontal,
		right = horizontal,
	}
end
function Rect.square(x)
	return {
		top = x,
		bottom = x,
		left = x,
		right = x,
	}
end
function Rect.quad(top, right, bottom, left)
	return {
		top = top,
		bottom = bottom,
		left = left,
		right = right,
	}
end

return Rect