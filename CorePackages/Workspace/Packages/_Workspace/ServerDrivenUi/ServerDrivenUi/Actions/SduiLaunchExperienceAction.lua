local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Cryo = require(parent.Cryo)
local GameLaunch = require(parent.GameLaunch)
local LaunchGame = GameLaunch.LaunchGame
local FFlagDeferInExperienceRbxmDownload = require(parent.SharedFlags).FFlagDeferInExperienceRbxmDownload
local SduiSharedContent = require(parent.SduiSharedContent)
local FFlagLuaAppFixLaunchGameSourceParam = require(parent.SharedFlags).FFlagLuaAppFixLaunchGameSourceParam

local FFlagSduiLaunchExperienceCheckPlayabilityBeforeLaunch = require(parent.SharedFlags).FFlagSduiLaunchExperienceCheckPlayabilityBeforeLaunch
local FFlagSduiActionsInheritPageSource = require(parent.SharedFlags).FFlagSduiActionsInheritPageSource

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating
local sduiReportGamePlayIntent = SduiSharedContent.sduiReportGamePlayIntent
local LaunchUnlessNotPlayable = require(parent.GamePlayButton).LaunchUnlessNotPlayable

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local executeAction = SduiCoreSystem.executeAction
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local LaunchExperience = SduiActionType.LaunchExperience

local function launchExperience(
	placeId: string,
	universeId: string?,
	p: string?,
	p2,
	analyticsContext,
	sduiContext,
	hasShownCompleteIarcRating: boolean?
)
	sduiReportGamePlayIntent({
		sduiContext = sduiContext,
		analyticsContext = analyticsContext,
		universeId = tostring(universeId or ""),
		placeId = placeId,
	})

	if FFlagLuaAppFixLaunchGameSourceParam then
		LaunchGame(
			placeId,
			nil,
			p2,
			nil,
			p,
			nil,
			if FFlagLuaAppPlayButtonShowedMaturityRating then hasShownCompleteIarcRating else nil
		)
	else
		LaunchGame(
			placeId,
			p,
			p2,
			nil,
			nil,
			nil,
			if FFlagLuaAppPlayButtonShowedMaturityRating then hasShownCompleteIarcRating else nil
		)
	end
end

local function SduiLaunchExperienceAction(p, analyticsContext, sduiContext, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		sduiContext.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = LaunchExperience,
			message = "Missing actionParams",
		}, sduiContext.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")

	local placeId = actionParams.placeId
	if placeId == nil then
		sduiContext.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = LaunchExperience,
			message = "Missing placeId",
			propName = "placeId",
		}, sduiContext.appPage)
		return
	end

	local universeId = actionParams.universeId
	local launchSource = actionParams.launchSource

	if FFlagSduiActionsInheritPageSource and (launchSource == nil or launchSource == "") then
		local actionTelemetryFieldValue = getActionTelemetryFieldValue(p, analyticsContext, "launchSource")
		if actionTelemetryFieldValue == nil or actionTelemetryFieldValue == "" then
			actionTelemetryFieldValue = getActionTelemetryFieldValue(p, analyticsContext, "channel")
		end
		if actionTelemetryFieldValue ~= nil and actionTelemetryFieldValue ~= "" then
			launchSource = tostring(actionTelemetryFieldValue)
		else
			launchSource = nil
		end
	end
	local experienceJoinData = actionParams.experienceJoinData

	local hasShownCompleteIarcRating =
		if FFlagLuaAppPlayButtonShowedMaturityRating then actionParams.hasShownCompleteIarcRating else nil

	if FFlagDeferInExperienceRbxmDownload then
		experienceJoinData = Cryo.Dictionary.join(experienceJoinData or {}, { universeId = universeId })
	end

	if FFlagSduiLaunchExperienceCheckPlayabilityBeforeLaunch then
		if actionParams.checkPlayabilityBeforeLaunch == true then
			local function launch() -- 2 equivalent calls inferred from this helper
				launchExperience(
					placeId,
					universeId,
					launchSource,
					experienceJoinData,
					analyticsContext,
					sduiContext,
					if FFlagLuaAppPlayButtonShowedMaturityRating then hasShownCompleteIarcRating else nil
				)
			end

			if universeId == nil then
				sduiContext.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
					name = LaunchExperience,
					message = "Missing universeId for checkPlayabilityBeforeLaunch",
					propName = "universeId",
				}, sduiContext.appPage)
				launch() -- inferred equivalent call
				return
			end

			local dependencies = sduiContext.dependencies
			if dependencies.networking == nil then
				dependencies.logger.reportError(SduiErrorType.GetNilDependencies, {
					name = LaunchExperience,
					message = "checkPlayabilityBeforeLaunch requires networking dependency",
				}, sduiContext.appPage)
				launch() -- inferred equivalent call
				return
			end

			local function openGameDetails()
				local v = {
					actionType = SduiActionType.OpenGameDetails,
					actionParams = actionParams,
				}
				executeAction(v, analyticsContext, sduiContext)
			end

			dependencies.dispatch(
				LaunchUnlessNotPlayable(dependencies.networking, tostring(universeId), launch, openGameDetails)
			)
			return
		end

		launchExperience(
			placeId,
			universeId,
			launchSource,
			experienceJoinData,
			analyticsContext,
			sduiContext,
			if FFlagLuaAppPlayButtonShowedMaturityRating then hasShownCompleteIarcRating else nil
		)
	else
		sduiReportGamePlayIntent({
			sduiContext = sduiContext,
			analyticsContext = analyticsContext,
			universeId = tostring(universeId or ""),
			placeId = placeId,
		})

		if FFlagLuaAppFixLaunchGameSourceParam then
			LaunchGame(
				placeId,
				nil,
				experienceJoinData,
				nil,
				launchSource,
				nil,
				if FFlagLuaAppPlayButtonShowedMaturityRating then hasShownCompleteIarcRating else nil
			)
		else
			LaunchGame(
				placeId,
				launchSource,
				experienceJoinData,
				nil,
				nil,
				nil,
				if FFlagLuaAppPlayButtonShowedMaturityRating then hasShownCompleteIarcRating else nil
			)
		end
	end
end

return SduiLaunchExperienceAction