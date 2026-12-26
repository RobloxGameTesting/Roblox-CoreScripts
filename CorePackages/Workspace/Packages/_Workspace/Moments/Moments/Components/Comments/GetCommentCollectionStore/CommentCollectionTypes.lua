local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local MomentsTypes = require(parent.MomentsTypes)

local function pendingSentinel(p: string): string
	return `pending:{p}`
end

local function isPendingSentinel(text: string): boolean
	return string.sub(text, 1, 8) == "pending:"
end

return {
	LoadStatus = {
		Idle = "Idle",
		Loading = "Loading",
		Success = "Success",
		Failed = "Failed",
	},

	pendingSentinel = pendingSentinel,
	isPendingSentinel = isPendingSentinel,
}