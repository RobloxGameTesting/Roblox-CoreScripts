local GuiService = game:GetService("GuiService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent
local OpenEducationalPopup = require(Package.Thunks.OpenEducationalPopup)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)
local InGameMenuPolicy = require(Package.InGameMenuPolicy)
local UserLocalStore = require(Package.Utility.UserLocalStore)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local NativeCloseEventConnector = Roact.PureComponent:extend("NativeCloseEventConnector")

NativeCloseEventConnector.validateProps = t.strictInterface({
	isEducationalPopupEnabled = t.boolean,
	maxDisplayCount = t.integer,
	openEducationalPopup = t.optional(t.callback),
})

function NativeCloseEventConnector:init()
	function self.onNativeCloseConnect()
		if self.props.isEducationalPopupEnabled then
			RbxAnalyticsService:ReportCounter("LeaveGame_NativeClose", 1)

			local userLocalStore = UserLocalStore.new()
			self.props.openEducationalPopup(GuiService, userLocalStore, self.props.maxDisplayCount)
		end

		SendAnalytics(Constants.AnalyticsInGameMenuName, "LeaveGame_NativeClose", {})
	end
end

function NativeCloseEventConnector:render()
	return Roact.createElement(ExternalEventConnection, {
		event = GuiService.NativeClose,
		callback = self.onNativeCloseConnect,
	})
end

NativeCloseEventConnector = InGameMenuPolicy.connect(function(p, _)
	return {
		isEducationalPopupEnabled = p.enableEducationalPopup(),
		maxDisplayCount = p.educationalPopupMaxDisplayCount(),
	}
end)(NativeCloseEventConnector)

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		openEducationalPopup = function(GuiService, userLocalStore, maxDisplayCount)
			return callback(OpenEducationalPopup(GuiService, userLocalStore, maxDisplayCount))
		end,
	}
end)(NativeCloseEventConnector)