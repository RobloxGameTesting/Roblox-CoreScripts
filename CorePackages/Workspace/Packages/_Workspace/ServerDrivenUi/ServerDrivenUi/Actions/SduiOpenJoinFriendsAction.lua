local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function SduiOpenJoinFriendsAction(p, _, p2, guiObject)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenJoinFriends,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	local placeId = actionParams.placeId
	if placeId == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenJoinFriends,
			message = `Missing placeId: {placeId}`,
			propName = "placeId",
		}, p2.appPage)
		return
	end

	local universeId = actionParams.universeId
	if universeId == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenJoinFriends,
			message = `Missing universeId: {universeId}`,
			propName = "universeId",
		}, p2.appPage)
		return
	end

	if guiObject then
		local absoluteSize = guiObject.AbsoluteSize
		local absolutePosition = guiObject.AbsolutePosition
		local Game = {
			placeId = tostring(placeId),
			universeId = tostring(universeId),
		}
		p2.dependencies.dispatch(setCentralOverlay(CentralOverlayType.PlacesList, {
			game = Game,
			anchorSpaceSize = absoluteSize,
			anchorSpacePosition = absolutePosition,
		}))
	else
		p2.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
			name = SduiActionType.OpenJoinFriends,
			message = "Failed to execute -- missing guiObject anchor",
		}, p2.appPage)
	end
end

return SduiOpenJoinFriendsAction