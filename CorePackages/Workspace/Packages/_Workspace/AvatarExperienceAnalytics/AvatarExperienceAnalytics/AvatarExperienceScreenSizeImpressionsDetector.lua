local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local t = require(parent.t)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local GetShortcutBarStatusStore = require(parent.AppShortcutBarStore).GetShortcutBarStatusStore
local SharedFlags = require(parent.SharedFlags)

local FFlagUnifyShortcutBarFixImpressions = SharedFlags.FFlagUnifyShortcutBarFixImpressions

local AvatarExperienceImpressionsDetector = require(script.Parent.AvatarExperienceImpressionsDetector)

local AvatarExperienceScreenSizeImpressionsDetector = Roact.PureComponent:extend("AvatarExperienceScreenSizeImpressionsDetector")

AvatarExperienceScreenSizeImpressionsDetector.validateProps = t.strictInterface({
	parentRef = t.table,
	onRequestImpressionsSignal = t.table,
	appPage = t.optional(t.string),
	pageFilter = t.optional(t.callback),
	collectObjectsFunc = t.optional(t.callback),
	filterImpressionFunc = t.optional(t.callback),
	onImpressionsDetected = t.callback,

	screenSize = t.Vector2,
	globalGuiInset = t.table,
	topBarHeight = t.number,
	shortcutBarHeight = if FFlagUnifyShortcutBarFixImpressions then t.optional(t.number) else nil,
})

function AvatarExperienceScreenSizeImpressionsDetector.render(p)
	local screenSize = p.props.screenSize
	local topBarHeight = p.props.topBarHeight
	local globalGuiInset = p.props.globalGuiInset
	local shortcutBarHeight = FFlagUnifyShortcutBarFixImpressions and p.props.shortcutBarHeight or 0

	return Roact.createElement(AvatarExperienceImpressionsDetector, {
		parentRef = p.props.parentRef,
		onRequestImpressionsSignal = p.props.onRequestImpressionsSignal,
		viewPortBounds = {
			min = Vector2.new(0, topBarHeight),
			max = Vector2.new(screenSize.X, screenSize.Y - globalGuiInset.bottom - shortcutBarHeight),
		},
		appPage = p.props.appPage,
		pageFilter = p.props.pageFilter,
		collectObjectsFunc = p.props.collectObjectsFunc,
		filterImpressionFunc = p.props.filterImpressionFunc,
		onImpressionsDetected = p.props.onImpressionsDetected,
	})
end

AvatarExperienceScreenSizeImpressionsDetector = RoactRodux.connect(function(data, _)
	return {
		topBarHeight = data.TopBar.topBarHeight,
		globalGuiInset = data.GlobalGuiInset,
		screenSize = data.ScreenSize,
	}
end)(AvatarExperienceScreenSizeImpressionsDetector)

if FFlagUnifyShortcutBarFixImpressions then
	local AvatarExperienceScreenSizeImpressionsDetector2 = AvatarExperienceScreenSizeImpressionsDetector
	return function(p)
		local shortcutBarHeight = SignalsReact.useSignalState(GetShortcutBarStatusStore(false).getShortcutBarReservedHeight)

		return Roact.createElement(
			AvatarExperienceScreenSizeImpressionsDetector2,
			Cryo.Dictionary.join(p, { shortcutBarHeight = shortcutBarHeight })
		)
	end
end

return AvatarExperienceScreenSizeImpressionsDetector