local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local Foundation = require(parent.Foundation)
local InExperienceLocales = require(parent.InExperienceLocales)
local TransientUIOverlay = require(parent.TransientUIOverlay)
local CloudPlayTelemetry = require(InExperienceCloudPlay.CloudPlayTelemetry)
local DefaultLoadingScreen = require(InExperienceCloudPlay.DefaultLoadingScreen)
local UnsuccessfulJoin = require(InExperienceCloudPlay.UnsuccessfulJoin)

local defineFastInt = game:DefineFastInt("CloudPlayUnsuccessfulJoinSnackbarSeconds", 7)

local function showUnsuccessfulJoinSnackbar(object)
	local success, result = UnsuccessfulJoin.consumeUnsuccessfulJoin()
	if not success then
		return
	end

	local function show()
		TransientUIOverlay.displaySnackbar({
			kind = "snackbar",
			title = object:Format("Feature.CloudClient.Label.CloudPlayJoinFailed"),
			icon = Foundation.Enums.IconName.TriangleExclamation,
		}, defineFastInt)

		CloudPlayTelemetry.logUnsuccessfulJoinSnackbarShown(result, "connection_failure")
	end

	if DefaultLoadingScreen.isRemoved() then
		show()
	else
		local fn
		fn = DefaultLoadingScreen.subscribeRemoved(function()
			fn()
			show()
		end)
	end
end

return showUnsuccessfulJoinSnackbar