local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local Display = require(parent.Display)
local GetDisplayStore = Display.GetDisplayStore
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConditionalPropTypes = require(SduiCoreSystem.ConditionalProps.SduiConditionalPropTypes)
local checkResponsiveConditions = require(SduiCoreSystem.SduiResponsiveHelpers).checkResponsiveConditions

local function SduiResponsiveDetector(data)
	local allConditionalProps = data.allConditionalProps
	local setFailedResponsivePropIndexes = data.setFailedResponsivePropIndexes
	local sduiContext = data.sduiContext
	local getViewportSize = GetDisplayStore(false).getViewportSize
	local getLastInputType = GetInputModeStore(false).getLastInputType
	local getPreferredInputType = GetInputModeStore(false).getPreferredInputType
	local getIsSpatial = GetDisplayStore(false).getIsSpatial

	React.useLayoutEffect(
		function()
			local v = {}

			local function checkConditions(
				viewportSize: Vector2,
				lastInputType: string,
				preferredInputType: string,
				isSpatial: boolean
			)
				local failedResponsivePropIndexes = checkResponsiveConditions(
					allConditionalProps,
					viewportSize,
					lastInputType,
					preferredInputType,
					isSpatial,
					sduiContext
				)

				local found
				for k, failedResponsivePropIndex in failedResponsivePropIndexes do
					if (not not v[k]) ~= not not failedResponsivePropIndex then
						found = true
						break
					end
				end
				if not found then
					for k, v2 in v do
						if (not not failedResponsivePropIndexes[k]) ~= not not v2 then
							found = true
							break
						end
					end
				end
				if found then
					v = failedResponsivePropIndexes
					setFailedResponsivePropIndexes(failedResponsivePropIndexes)
				end
			end

			checkConditions(
				getViewportSize(false),
				getLastInputType(false),
				getPreferredInputType(false),
				getIsSpatial(false)
			)

			return Signals.createEffect(function(p)
				checkConditions(
					getViewportSize(p),
					getLastInputType(p),
					getPreferredInputType(p),
					getIsSpatial(p)
				)
			end)
		end,
		{
			getViewportSize,
			getLastInputType,
			getPreferredInputType,
			getIsSpatial,
			allConditionalProps,
			setFailedResponsivePropIndexes,
			sduiContext,
		}
	)

	return nil
end

return React.memo(SduiResponsiveDetector)