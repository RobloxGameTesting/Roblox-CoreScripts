local parent = script.Parent
local parent2 = parent.Parent
local UserLib = require(parent2.UserLib)

return {
	AppBlox = require(parent2.AppBlox),
	Cryo = require(parent2.Cryo),
	Dash = require(parent2.Dash),
	LocalStorage = require(parent2.LocalStorage),
	Rodux = require(parent2.Rodux),
	Roact = require(parent2.Roact),
	RoactRodux = require(parent2.RoactRodux),
	RoactServices = require(parent2.RoactServices),
	React = require(parent2.React),
	ReactRoblox = require(parent2.ReactRoblox),
	UIBlox = require(parent2.UIBlox),
	Localization = require(parent2.Localization),
	NotificationModalsManager = require(parent2.NotificationModalsManager),
	RobloxAppHooks = require(parent2.RobloxAppHooks),
	RobloxAppEnums = require(parent2.RobloxAppEnums),
	RoactServiceTags = require(parent2.RoactServiceTags),
	Hooks = { dependencyArray = require(parent2.RoactUtils).Hooks.dependencyArray },
	LuauPolyfill = require(parent2.LuauPolyfill),
	t = require(parent2.t),
	ToastNotificationsProtocol = require(parent2.ToastNotificationsProtocol).ToastNotificationProtocol,
	ToastNotificationProtocolEnums = require(parent2.ToastNotificationsProtocol).ToastNotificationProtocolEnums,
	UserLib = UserLib,
	getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions,
	UserLibConstants = UserLib.Utils.Constants,
	Lumberyak = require(parent2.Lumberyak),
	SharedFlags = require(parent2.SharedFlags),
	Signal = require(parent2.AppCommonLib).Signal,
}