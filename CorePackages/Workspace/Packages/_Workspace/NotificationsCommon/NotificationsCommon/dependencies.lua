local parent = script.Parent
local parent2 = parent.Parent
local UserLib = require(parent2.UserLib)

return {
	ToastNotificationsProtocol = require(parent2.ToastNotificationsProtocol).ToastNotificationProtocol,

	React = require(parent2.React),

	UIBlox = require(parent2.UIBlox),

	UserLib = UserLib,
	getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions,
	UserLibConstants = UserLib.Utils.Constants,
}