local Package = script.Parent.Parent
local parent = Package.Parent

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Signals = require(parent.Signals)
local resolveDisplayName = require(Package.Common.resolveDisplayName)
local getHeadshotThumbnail = require(Package.Common.getHeadshotThumbnail)
local PlayerListContextMenuTelemetryAction = require(script.Parent.PlayerListContextMenuTelemetryAction)

local PlayerListContextMenuTelemetry
local function getContextMenuTelemetry() -- 3 equivalent calls inferred from this helper
	if PlayerListContextMenuTelemetry == nil then
		PlayerListContextMenuTelemetry = require(script.Parent.PlayerListContextMenuTelemetry)
	end
	return PlayerListContextMenuTelemetry
end

local signal, fn = Signals.createSignal(nil)

local signal2, fn2 = Signals.createSignal(nil)

local byOnceGroup = {}
local count = 0

local function consumeOnceGroup(onceGroup: string) -- 2 equivalent calls inferred from this helper
	count += 1
	local v = count
	byOnceGroup[onceGroup] = v
	task.delay(5, function()
		if byOnceGroup[onceGroup] == v then
			byOnceGroup[onceGroup] = nil
		end
	end)
end

local function setMenuData(menuData)
	local flag = menuData ~= nil and signal(false) == nil
	fn2(nil)
	table.clear(byOnceGroup)
	fn(menuData)
	if flag then
		getContextMenuTelemetry().logAction("menu_open", menuData.telemetry) -- inferred equivalent call
	end
end

local currentContextMenuOpener
local currentOnDismiss
local currentSuppressNextDismissRestore = false

local count2 = 0

local function closeContextMenu()
	local result = signal(false)
	count2 += 1
	fn2(nil)
	if result == nil then
		return
	end
	getContextMenuTelemetry().logAction("menu_close", result.telemetry) -- inferred equivalent call
	fn2(nil)
	table.clear(byOnceGroup)
	fn(nil)

	if currentOnDismiss then
		currentOnDismiss()
	end
end

local function setOnDismiss(onDismiss)
	currentOnDismiss = onDismiss
end

local function setSuppressNextDismissRestore(suppressNextDismissRestore: boolean)
	currentSuppressNextDismissRestore = suppressNextDismissRestore
end

local function takeSuppressNextDismissRestore()
	local previousSuppressNextDismissRestore = currentSuppressNextDismissRestore
	currentSuppressNextDismissRestore = false
	return previousSuppressNextDismissRestore
end

local function setMenuDataIfCurrent(menuData, menuDataIfCurrent: number): boolean
	if menuDataIfCurrent ~= count2 then
		return false
	end
	setMenuData(menuData)
	return true
end

local function buildMenuHeader(player) -- 1 equivalent call inferred from this helper
	return {
		displayName = resolveDisplayName(player),
		username = `@{player.Name}`,
		thumbnail = getHeadshotThumbnail(player.UserId),
	}
end

local function fallbackMenuData(player, anchorPosition: Vector2?)
	local items = {}
	if GuiService:GetInspectMenuEnabled() then
		table.insert(items, {
			key = "examine",
			label = "Examine avatar",
			telemetryAction = "avatar_examine",
			onActivated = function()
				GuiService:InspectPlayerFromUserIdWithCtx(player.UserId, "leaderBoard")
				closeContextMenu()
			end,
		})
	end
	local localPlayer = Players.LocalPlayer
	return {
		player = player,
		header = buildMenuHeader(player), -- inferred equivalent call
		items = items,
		anchorPosition = anchorPosition,
		telemetry = { isSelf = localPlayer ~= nil and player == localPlayer },
	}
end

local function openContextMenu(player, anchorPosition: Vector2?, p) -- 1 equivalent call inferred from this helper
	count2 += 1

	fn2(nil)
	if currentContextMenuOpener then
		currentContextMenuOpener(player, anchorPosition, count2, p)
	else
		setMenuData(fallbackMenuData(player, anchorPosition))
	end
end

local v
local currentPlayer

local function getAnchorRow()
	local result = signal(false)
	if result == nil or result.player ~= currentPlayer then
		return nil
	end
	return v
end

local function toggleContextMenu(player, anchorPosition: Vector2?, p)
	local result = signal(false)
	if result ~= nil and result.player == player then
		closeContextMenu()
		return
	end
	currentPlayer = player
	v = p
	openContextMenu(player, anchorPosition) -- inferred equivalent call
end

local function setContextMenuOpener(contextMenuOpener)
	currentContextMenuOpener = contextMenuOpener
end

local function reset()
	count2 += 1
	fn2(nil)
	table.clear(byOnceGroup)
	fn(nil)

	fn2(nil)
	currentContextMenuOpener = nil
	currentOnDismiss = nil
	currentSuppressNextDismissRestore = false
	v = nil
	currentPlayer = nil
end

local function logItemActivated(data) -- 2 equivalent calls inferred from this helper
	if data.telemetryAction ~= nil then
		local result = signal(false)
		getContextMenuTelemetry().logAction(data.telemetryAction, result and result.telemetry) -- inferred equivalent call
	end
end

local function activateMenuItem(data)
	if data.onceGroup ~= nil and byOnceGroup[data.onceGroup] ~= nil then
		return
	end

	if data.requiresConfirm then
		if signal2() == data.key then
			if data.onceGroup ~= nil then
				consumeOnceGroup(data.onceGroup) -- inferred equivalent call
			end
			fn2(nil)
			logItemActivated(data) -- inferred equivalent call
			if data.onActivated then
				data.onActivated()
			end
		else
			fn2(data.key)
		end
		return
	end

	if signal2() ~= nil then
		fn2(nil)
	end
	if data.onceGroup ~= nil then
		consumeOnceGroup(data.onceGroup) -- inferred equivalent call
	end
	logItemActivated(data) -- inferred equivalent call
	if data.onActivated then
		data.onActivated()
	end
end

return {
	getMenuData = signal,
	setMenuData = setMenuData,
	setMenuDataIfCurrent = setMenuDataIfCurrent,
	openContextMenu = openContextMenu,
	toggleContextMenu = toggleContextMenu,
	getAnchorRow = getAnchorRow,
	closeContextMenu = closeContextMenu,
	setContextMenuOpener = setContextMenuOpener,
	setOnDismiss = setOnDismiss,
	setSuppressNextDismissRestore = setSuppressNextDismissRestore,
	takeSuppressNextDismissRestore = takeSuppressNextDismissRestore,
	buildMenuHeader = buildMenuHeader,
	reset = reset,
	getPendingConfirmKey = signal2,
	activateMenuItem = activateMenuItem,
}