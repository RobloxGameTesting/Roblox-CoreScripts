local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AmpUpsell = require(parent.AmpUpsell)
local Navigation = require(parent.Navigation)
local NavigationRodux = require(parent.NavigationRodux)
local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local SharedFlags = require(parent.SharedFlags)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useNavigationFocus = Navigation.useNavigationFocus

local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum
local ActionStatusEnum = AmpUpsell.AmpEnums.ActionStatusEnum
local OpenAmpWizardContainer = AmpUpsell.OpenAmpWizardContainer
local NavigateBack = NavigationRodux.Thunks.NavigateBack
local NavigateSideways = NavigationRodux.Thunks.NavigateSideways
local NavigationCommands = RobloxAppNavigation.NavigationCommands

local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature = SharedFlags.FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature
local FStringCoreContentAmpNameSpace = SharedFlags.FStringCoreContentAmpNameSpace
local defineFastInt = game:DefineFastInt("BuildPolicyRefreshTimeoutMs", 4000)
local defineFastFlag = game:DefineFastFlag("BuildEligibilityDialogNavigateHome", false)

local status = table.freeze({
	Prompting = "Prompting",
	Refreshing = "Refreshing",
	Ineligible = "Ineligible",
	Error = "Error",
	Leaving = "Leaving",
})

local function wasCancelled(items): boolean -- 1 equivalent call inferred from this helper
	if items == nil then
		return false
	end

	for _, item in items do
		if item == ActionStatusEnum.Cancelled then
			return true
		end
	end

	return false
end

local function useBuildPageEligibility(flag: boolean)
	local appPolicy, v = UniversalAppPolicy.useAppPolicy(function(p)
		if not flag then
			return true, true
		end
		return p.getCanViewBuild(), p.getCanUseBuild()
	end)
	local dispatch = useDispatch()
	local current = useNavigationFocus()
	local ref = React.useRef(false)
	local ref2 = React.useRef(current)
	local ref3 = React.useRef(0)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(status.Prompting)

	local callback = React.useCallback(function()
		ref.current = false
		ref3.current += 1
		setState(false)
		setState2(status.Leaving)
		if FFlagSignalsNavP3Dispatch then
			NavigationCommands.back(true)
		else
			dispatch(NavigateBack(true))
		end
	end, { dispatch })

	local onDialogDismiss = if defineFastFlag
		then React.useCallback(function()
			ref.current = false
			ref3.current += 1
			setState(false)
			setState2(status.Leaving)
			if FFlagSignalsNavP3Dispatch then
				NavigationCommands.sideways({ routeName = AppPage.Home }, true)
			else
				dispatch(NavigateSideways({ name = AppPage.Home }, true))
			end
		end, { dispatch })
		else callback

	local callback2 = React.useCallback(function()
		setState(false)
		setState2(status.Refreshing)
		ref3.current += 1
		local current = ref3.current

		task.delay(defineFastInt / 1000, function()
			if ref3.current ~= current then
				return
			end

			local appFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies()
			local canViewBuild = appFeaturePolicies.getCanViewBuild()
			local canUseBuild = appFeaturePolicies.getCanUseBuild()

			if canUseBuild then
				setState(true)
			elseif canViewBuild then
				setState2(status.Error)
			else
				setState2(status.Ineligible)
			end
		end)
	end, {})

	local callback3 = React.useCallback(function(p, items)
		if p == AccessResponseEnum.Granted then
			callback2()
		elseif wasCancelled(items) then -- inferred equivalent call
			callback()
		else
			setState2(status.Error)
		end
	end, { callback2, callback })

	React.useEffect(function()
		local refCurrent = ref2.current
		ref2.current = current

		if current and not refCurrent and state2 == status.Prompting then
			ref.current = false
		elseif current and not refCurrent and state2 == status.Leaving then
			ref.current = false
			setState2(status.Prompting)
		end
	end, { current, state2 })

	React.useEffect(function()
		if not flag then
			return
		end

		if v then
			ref3.current += 1
			ref.current = false
			setState(false)
			setState2(status.Prompting)
		elseif not appPolicy then
			ref3.current += 1
			setState(false)
			setState2(status.Ineligible)
		end
	end, { appPolicy, v, flag })

	React.useEffect(
		function()
			if not flag or not current or state2 ~= status.Prompting or v or not appPolicy or ref.current then
				return
			end

			ref.current = true
			dispatch(
				OpenAmpWizardContainer(
					FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature,
					callback3,
					nil,
					"BuildPage",
					nil,
					FStringCoreContentAmpNameSpace
				)
			)
		end,
		{
			appPolicy,
			v,
			dispatch,
			flag,
			callback3,
			current,
			state2,
		}
	)

	React.useEffect(function()
		return function()
			ref3.current += 1
		end
	end, {})

	local canEnterBuild = not flag or v or state
	local status2 = if not canEnterBuild and not appPolicy then status.Ineligible else state2

	return {
		canEnterBuild = canEnterBuild,
		status = status2,
		onDialogDismiss = onDialogDismiss,
	}
end

return {
	Status = status,
	useBuildPageEligibility = useBuildPageEligibility,
}