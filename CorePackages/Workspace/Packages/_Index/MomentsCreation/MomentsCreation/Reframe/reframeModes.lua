local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)

local ReframeModes = {}

ReframeModes.CROPS = { "9:16", "4:5", "1:1", "16:9" }

ReframeModes.MODES = {
	{ id = "original", icon = BuilderIcons.Icon.VideoCamera },
	{ id = "follow", icon = BuilderIcons.Icon.PersonWalking },
	{ id = "front", icon = BuilderIcons.Icon.FrameFace },
	{ id = "above", icon = BuilderIcons.Icon.ArrowDownToLine },
	{ id = "orbit", icon = BuilderIcons.Icon.ArrowSpinClockwise },
	{ id = "drone", icon = BuilderIcons.Icon.ArrowUpFromLine },
	{ id = "action", icon = BuilderIcons.Icon.RectanglePlayStacked },
}

ReframeModes.DEFAULT_DISTANCE = 0.7

local v = {
	crop = "9:16",
	mode = "follow",
	distance = ReframeModes.DEFAULT_DISTANCE,
	reverse = false,
}
ReframeModes.DEFAULT_DRAFT = table.freeze(v)

ReframeModes.ACTION_SHOT_MIN_SECONDS = 2

function ReframeModes.hasAdjustments(kind: string): boolean
	return kind ~= "original" and kind ~= "action"
end

function ReframeModes.isReversible(kind: string): boolean
	return kind == "orbit" or kind == "drone"
end

function ReframeModes.isModeEnabled(kind: string, p: number?): boolean
	if kind == "action" and p ~= nil then
		return ReframeModes.ACTION_SHOT_MIN_SECONDS <= p
	end
	return true
end

function ReframeModes.withMode(p, mode: string)
	return {
		crop = p.crop,
		mode = mode,
		distance = p.distance,
		reverse = false,
	}
end

function ReframeModes.withReset(data)
	return {
		crop = data.crop,
		mode = data.mode,
		distance = ReframeModes.DEFAULT_DISTANCE,
		reverse = data.reverse,
	}
end

function ReframeModes.isAdjusted(p): boolean
	return p.distance ~= ReframeModes.DEFAULT_DISTANCE
end

function ReframeModes.framesTheSame(a, b): boolean
	local v = a or ReframeModes.DEFAULT_DRAFT
	local v2 = b or ReframeModes.DEFAULT_DRAFT
	return v.crop == v2.crop and v.mode == v2.mode and v.distance == v2.distance and v.reverse == v2.reverse
end

return ReframeModes