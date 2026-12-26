local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local ProgressLoading = require(parent.ProgressLoading)
local launchExperience = require(parent.BuildExperiencePlaytestLaunch.launchExperience)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local PregameOverride = ProgressLoading.PregameOverride

local function renderPregameSkeleton(props)
	local LibraryPregameSkeleton = require(BuildExperience.Components.Library.LibraryPregameSkeleton)
	return React.createElement(LibraryPregameSkeleton, props)
end

local function openLibrary(placeId: number, p: string?)
	sendBuildExperienceEvent("LIBRARY_IMPRESSION", { placeId = placeId, conversationId = p }, {
		phase = "requested",
		surface = "App",
	})
	if FFlagBuildExperienceLibrary then
		PregameOverride.setPregameOverride({ placeId = placeId, render = renderPregameSkeleton })
	end
	launchExperience(placeId, "BuildLibrary", false, { sessionId = p })
end

return openLibrary