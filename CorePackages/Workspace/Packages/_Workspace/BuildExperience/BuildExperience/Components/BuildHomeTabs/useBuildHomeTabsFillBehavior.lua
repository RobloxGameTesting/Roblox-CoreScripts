local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local formFactor = require(parent.FormFactor).Enums.FormFactor
local RoactUtils = require(parent.RoactUtils)

local FillBehavior = Foundation.Enums.FillBehavior
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function selectFormFactor(p)
	return p.FormFactor
end

local function useBuildHomeTabsFillBehavior()
	local compact = useSelector(selectFormFactor)

	return if compact == formFactor.COMPACT then FillBehavior.Fill else FillBehavior.Fit
end

return useBuildHomeTabsFillBehavior