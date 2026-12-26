local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local DiscoveryTypes = require(parent.DiscoveryTypes)
local EnumIgrsRating = DiscoveryTypes.EnumIgrsRating
local SharedFlags = require(parent.SharedFlags)

local FFlagLuaAppAddIgrsImages = SharedFlags.FFlagLuaAppAddIgrsImages

local dict = {
	[EnumIgrsRating.IgrsThirteenPlus] = "rbxasset://textures/ui/LuaApp/icons/GameDetails/contentRating/igrs-13.png",
	[EnumIgrsRating.IgrsFifteenPlus] = "rbxasset://textures/ui/LuaApp/icons/GameDetails/contentRating/igrs-15.png",
	[EnumIgrsRating.IgrsEighteenPlus] = "rbxasset://textures/ui/LuaApp/icons/GameDetails/contentRating/igrs-18.png",
	[EnumIgrsRating.IgrsUnrated] = "rbxasset://textures/ui/LuaApp/icons/GameDetails/contentRating/igrs-pending.png",
}

if FFlagLuaAppAddIgrsImages then
	if EnumIgrsRating.IgrsThreePlus then
		dict[EnumIgrsRating.IgrsThreePlus] = "rbxasset://textures/ui/LuaApp/icons/GameDetails/contentRating/igrs-3.png"
	end

	if EnumIgrsRating.IgrsSevenPlus then
		dict[EnumIgrsRating.IgrsSevenPlus] = "rbxasset://textures/ui/LuaApp/icons/GameDetails/contentRating/igrs-7.png"
	end
end

local function getIgrsImage(key)
	if not dict[key] then
		DiscoveryEventErrorLogger.reportError("getIgrsImage", `Invalid IGRS rating: {key}`)
		return nil
	end

	return dict[key]
end

return { getIgrsImage = getIgrsImage }