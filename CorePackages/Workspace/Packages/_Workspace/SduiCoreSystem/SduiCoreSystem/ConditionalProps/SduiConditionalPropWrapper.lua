local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore
local compareSduiProps = require(SduiCoreSystem.compareSduiProps)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiResponsiveDetector = require(SduiCoreSystem.ConditionalProps.SduiResponsiveDetector)
local SduiPresenceDetector = require(SduiCoreSystem.ConditionalProps.SduiPresenceDetector)
local Display = require(parent.Display)
local GetDisplayStore = Display.GetDisplayStore

local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local FFlagSduiConditionalPropsAppPolicyCondition = require(parent.SharedFlags).FFlagSduiConditionalPropsAppPolicyCondition
local checkAppPolicyCondition = require(SduiCoreSystem.ConditionalProps.checkAppPolicyCondition)
local checkPresenceConditions = require(SduiCoreSystem.ConditionalProps.checkPresenceConditions)
local checkResponsiveConditions = require(SduiCoreSystem.SduiResponsiveHelpers).checkResponsiveConditions
local SduiConditionalPropTypes = require(SduiCoreSystem.ConditionalProps.SduiConditionalPropTypes)
local SduiConditionKey = SduiConditionalPropTypes.SduiConditionKey
local SduiResponsiveKey = SduiConditionalPropTypes.SduiResponsiveKey

local v = {}

local function SduiConditionalPropWrapper(props)
	local sduiContext = props.sduiContext
	sduiContext.dependencies.instrumentation:startTimerFlow("SduiConditionalPropWrapper")

	local conditionalProps = props.componentConfig.conditionalProps
	local dataStore = sduiContext.dataStore

	local result = React.useMemo(function()
		local v = {}
		if not conditionalProps then
			return v
		end
		assert(conditionalProps, "conditionalProps must exist")
		for _, conditionalProp in conditionalProps do
			if conditionalProp.conditions then
				for k, _ in conditionalProp.conditions do
					if k == SduiConditionKey.friendInGame then
						v.hasPresenceProp = true
					elseif SduiResponsiveKey[k] ~= nil then
						v.hasResponsiveProp = true
					else
						v.hasCustomProp = true
					end
				end
			end
		end
		return v
	end, { conditionalProps })

	local state, setState = React.useState(nil)
	local setCustomConditionState = React.useCallback(function(key: string, p)
		setState(function(dict)
			if dict == nil and p == nil then
				return dict
			elseif dict == nil then
				return { [key] = p }
			elseif dict[key] == p then
				return dict
			end
			local clone = table.clone(dict)
			clone[key] = p
			return clone
		end)
	end, {})

	local failedResponsivePropIndexes, setFailedResponsivePropIndexes = React.useState(function()
		if result.hasResponsiveProp then
			local getViewportSize = GetDisplayStore(false).getViewportSize
			local getLastInputType = GetInputModeStore(false).getLastInputType
			local getPreferredInputType = GetInputModeStore(false).getPreferredInputType
			local getIsSpatial = GetDisplayStore(false).getIsSpatial

			return checkResponsiveConditions(
				conditionalProps,
				getViewportSize(false),
				getLastInputType(false),
				getPreferredInputType(false),
				getIsSpatial(false),
				sduiContext
			)
		end
		return v
	end)

	local failedPresencePropIndexes, setFailedPresencePropIndexes = React.useState(function()
		if result.hasPresenceProp then
			return checkPresenceConditions(conditionalProps, dataStore.social.getInGameFriendsByGame(false))
		end
		return v
	end)

	local callback = React.useCallback(function(key: number, p)
		if failedResponsivePropIndexes[key] or failedPresencePropIndexes[key] then
			return false
		end
		if p.conditions then
			local condition
			if FFlagSduiConditionalPropsAppPolicyCondition then
				condition = p.conditions[SduiConditionKey.appPolicy]
			end

			if
				condition ~= nil
				and not checkAppPolicyCondition(UniversalAppPolicy.getAppFeaturePolicies(), condition)
			then
				return false
			end

			for k, condition2 in p.conditions do
				if SduiResponsiveKey[k] == nil and k ~= SduiConditionKey.friendInGame then
					if not FFlagSduiConditionalPropsAppPolicyCondition or condition == nil then
						return state and state[k] == condition2 or false
					end

					if k ~= SduiConditionKey.appPolicy and (not state or state[k] ~= condition2) then
						return false
					end
				end
			end
		end

		return true
	end, { failedResponsivePropIndexes, failedPresencePropIndexes, state })

	local conditionalProps2 = React.useMemo(function()
		local v = { setCustomConditionState = setCustomConditionState }

		if conditionalProps then
			for k, conditionalProp in conditionalProps do
				if conditionalProp.propOverrides and callback(k, conditionalProp) then
					v = Cryo.Dictionary.join(v, conditionalProp.propOverrides)
				end
			end
		end

		return v
	end, { callback, conditionalProps, setCustomConditionState })

	local children = React.useMemo(
		function()
			if not conditionalProps then
				return {}
			end
			assert(conditionalProps, "conditionalProps must exist")

			local v = ({})

			if result.hasPresenceProp then
				v.PresenceDetector = React.createElement(SduiPresenceDetector, {
					setFailedPresencePropIndexes = setFailedPresencePropIndexes,
					sduiContext = sduiContext,
					allConditionalProps = conditionalProps,
				})
			end

			if result.hasResponsiveProp then
				v.ResponsiveDetector = React.createElement(SduiResponsiveDetector, {
					setFailedResponsivePropIndexes = setFailedResponsivePropIndexes,
					sduiContext = sduiContext,
					allConditionalProps = conditionalProps,
				})
			end

			return v
		end,
		{
			conditionalProps,
			sduiContext,
			result,
		}
	)

	children.WrappedComponent = React.useMemo(function()
		return React.createElement(
			props.wrappedComponent,
			Cryo.Dictionary.join(props, { conditionalProps = conditionalProps2 })
		)
	end, { props.wrappedComponent, conditionalProps2, props })

	sduiContext.dependencies.instrumentation:stopTimerFlow("SduiConditionalPropWrapper", sduiContext)

	return React.createElement(React.Fragment, nil, children)
end

return React.memo(SduiConditionalPropWrapper, compareSduiProps)