local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)

local function fade(style) -- 2 equivalent calls inferred from this helper
	local remaining = 1 - (style.Transparency or 0)
	local halfRemaining = remaining * 0.5
	return {
		Color3 = style.Color3,
		Transparency = 1 - halfRemaining,
	}
end

local function getBubbleTone(flag: boolean, p, flag2: boolean?)
	local v
	if flag then
		v = {
			backgroundStyle = p.Color.System.Emphasis,
			textStyle = p.Color.ActionEmphasis.Foreground,
		}
	else
		v = {
			backgroundStyle = p.Color.Shift.Shift_400,
			textStyle = p.Color.Content.Emphasis,
		}
	end
	if flag2 then
		return {
			backgroundStyle = fade(v.backgroundStyle), -- inferred equivalent call
			textStyle = fade(v.textStyle), -- inferred equivalent call
		}
	end
	return v
end

return getBubbleTone