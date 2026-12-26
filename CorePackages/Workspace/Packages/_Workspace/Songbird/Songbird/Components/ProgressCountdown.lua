local Songbird = script:FindFirstAncestor("Songbird")

local Cryo = require(Songbird.Parent.Cryo)
local React = require(Songbird.Parent.React)
local Foundation = require(Songbird.Parent.Foundation)

local useCallback = React.useCallback

local v = { counterType = "Remaining" }

local function secondsToHHM(seconds: number): string
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	local seconds2 = seconds % 60

	if hours > 0 then
		return string.format("%i:%02i:%02i", hours, minutes, seconds2)
	end
	return string.format("%i:%02i", minutes, seconds2)
end

local function ProgressCountdown(p)
	local joined = Cryo.Dictionary.join(v, p)

	local callback = useCallback(function(x: number)
		if joined.counterType == "Remaining" then
			local seconds = math.floor(joined.timeLength - x)
			return "-" .. secondsToHHM(seconds)
		end
		return secondsToHHM(math.ceil(x))
	end, { joined.timeLength })

	return React.createElement(Foundation.Text, {
		tag = {
			["auto-xy text-label-medium content-muted"] = true,
			["align-x-right"] = joined.counterType == "Remaining",
		},
		Text = joined.timePosition:map(callback),
		LayoutOrder = joined.LayoutOrder,
	})
end

return ProgressCountdown