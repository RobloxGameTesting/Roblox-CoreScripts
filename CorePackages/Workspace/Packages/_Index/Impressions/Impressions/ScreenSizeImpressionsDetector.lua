local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent

local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local t = require(parent.t)
local memoize = require(parent.AppCommonLib).memoize
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local GetShortcutBarStatusStore = require(parent.AppShortcutBarStore).GetShortcutBarStatusStore
local SharedFlags = require(parent.SharedFlags)

local FFlagUnifyShortcutBarFixImpressions = SharedFlags.FFlagUnifyShortcutBarFixImpressions

local ImpressionsDetector = require(script.Parent.ImpressionsDetector)

local ScreenSizeImpressionsDetector = Roact.PureComponent:extend("ScreenSizeImpressionsDetector")

ScreenSizeImpressionsDetector.validateProps = t.strictInterface({
	impressionsTag = t.string,
	parentRef = t.optional(t.table),
	onRequestImpressionsSignal = t.table,
	filterImpressionFunc = t.optional(t.callback),
	onImpressionsDetected = t.callback,
	skipZeroSizes = t.optional(t.boolean),

	screenSize = t.Vector2,
	globalGuiInset = t.table,
	topBarHeight = t.number,
	shortcutBarHeight = if FFlagUnifyShortcutBarFixImpressions then t.optional(t.number) else nil,
})

local memoize2 = memoize(
	function(y, vector: Vector2, p, p2: number?)
		return {
			min = Vector2.new(0, y),
			max = Vector2.new(
				vector.X,
				vector.Y - p.bottom - (FFlagUnifyShortcutBarFixImpressions and p2 or 0)
			),
		}
	end
)

function ScreenSizeImpressionsDetector.render(p)
	local screenSize = p.props.screenSize
	local topBarHeight = p.props.topBarHeight
	local globalGuiInset = p.props.globalGuiInset

	return Roact.createElement(ImpressionsDetector, {
		parentRef = p.props.parentRef,
		impressionsTag = p.props.impressionsTag,
		onRequestImpressionsSignal = p.props.onRequestImpressionsSignal,
		viewPortBounds = memoize2(
			topBarHeight,
			screenSize,
			globalGuiInset,
			if FFlagUnifyShortcutBarFixImpressions then p.props.shortcutBarHeight else nil
		),
		filterImpressionFunc = p.props.filterImpressionFunc,
		onImpressionsDetected = p.props.onImpressionsDetected,
		skipZeroSizes = p.props.skipZeroSizes,
	})
end

ScreenSizeImpressionsDetector = RoactRodux.connect(function(data, _)
	return {
		topBarHeight = data.TopBar.topBarHeight,
		globalGuiInset = data.GlobalGuiInset,
		screenSize = data.ScreenSize,
	}
end)(ScreenSizeImpressionsDetector)

if FFlagUnifyShortcutBarFixImpressions then
	local ScreenSizeImpressionsDetector2 = ScreenSizeImpressionsDetector
	return function(p)
		local shortcutBarHeight = SignalsReact.useSignalState(GetShortcutBarStatusStore(false).getShortcutBarReservedHeight)

		return Roact.createElement(
			ScreenSizeImpressionsDetector2,
			Cryo.Dictionary.join(p, { shortcutBarHeight = shortcutBarHeight })
		)
	end
end

return ScreenSizeImpressionsDetector