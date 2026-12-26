local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Roact = require(parent.Roact)

local SetScreenSize = require(parent.InExperienceContainer).SetScreenSize

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local Types = require(AmpUpsell.Common.Types)
local AppAmpWizardLaunchBridge = require(AmpUpsell.Common.AppAmpWizardLaunchBridge)
local WizardContainer = require(AmpUpsell.Components.WizardContainer)
local InExpWizardNavigator = require(AmpUpsell.Components.InExpWizardNavigator)
local InExperienceProviderContainer = require(parent.InExperienceContainer).InExperienceProviderContainer

game:DefineFastString("DummyAMPWizardAccessResponse", "Granted")
game:DefineFastString("DummyAMPWizardActionsTakenJSON", "{}")
local GetFFlagEnableDummyAMPWizard = require(AmpUpsell.Flags.GetFFlagEnableDummyAMPWizard)

local GetFFlagInExperienceContainerScreenSizeReducer = require(parent.SharedFlags).GetFFlagInExperienceContainerScreenSizeReducer
local GetFFlagMoveAmpUpsellOffNavigateDown = require(parent.SharedFlags).GetFFlagMoveAmpUpsellOffNavigateDown
local defineFastInt = game:DefineFastInt("InExpAmpWizardDisplayOrder", 6)

local FFlagRouteStandaloneAmpThroughUniversalApp = require(parent.SharedFlags).FFlagRouteStandaloneAmpThroughUniversalApp

local ApolloProvider = require(parent.ApolloClient).ApolloProvider

local root

local function WizardScreenGui(props)
	local dispatch = useDispatch()
	local displayOrder = defineFastInt
	if props and props.displayOrder then
		displayOrder = props.displayOrder
	end
	local onTopOfCoreBlur
	if props and props.onTopOfCoreBlur then
		onTopOfCoreBlur = true
	end
	return React.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		DisplayOrder = displayOrder,
		Enabled = true,
		OnTopOfCoreBlur = onTopOfCoreBlur,
		[Roact.Change.AbsoluteSize] = function(guiObject)
			dispatch(SetScreenSize(guiObject.AbsoluteSize))
		end,
	}, {
		React.createElement(InExpWizardNavigator, {
			screenProps = { extraProps = props },
		}),
	})
end

local function renderAmpWizard(props, client)
	if root == nil then
		local CoreGui = game:GetService("CoreGui")
		local ampWizard = Instance.new("Folder")
		ampWizard.Name = "AmpWizard"
		ampWizard.Parent = CoreGui

		root = ReactRoblox.createRoot(ampWizard)
	end

	local children = React.createElement(InExperienceProviderContainer, {}, React.createElement(WizardScreenGui, props))
	if client then
		root:render(React.createElement(ApolloProvider, { client = client }, children))
	else
		root:render(children)
	end
end

local function OpenAmpWizardContainerInExp(
	featureName: string,
	completionCallback,
	recourseData,
	entryPointEventCtx: string?,
	extraParameters,
	nameSpace: string?,
	client,
	displayOrder: number?,
	onTopOfCoreBlur: boolean?,
	usePrologue: boolean?,
	prologueOptions
)
	if GetFFlagEnableDummyAMPWizard() then
		task.delay(0.5, function()
			if completionCallback then
				local dummyAMPWizardAccessResponse = game:GetFastString("DummyAMPWizardAccessResponse")
				local dummyAMPWizardActionsTakenJSON = game:GetFastString("DummyAMPWizardActionsTakenJSON")

				local decoded

				if pcall(function()
					HttpService:JSONDecode(dummyAMPWizardActionsTakenJSON)
				end) then
					decoded = HttpService:JSONDecode(dummyAMPWizardActionsTakenJSON)
				else
					print("Failed to decode DummyWizardActionsTakenJSON, not calling completionCallback")
					return
				end

				completionCallback(dummyAMPWizardAccessResponse, decoded)
			end
		end)
		return
	end

	if FFlagRouteStandaloneAmpThroughUniversalApp and AppAmpWizardLaunchBridge.requestOpen({
		featureName = featureName,
		nameSpace = nameSpace,
		recourseData = recourseData,
		entryPointEventCtx = entryPointEventCtx,
		extraParameters = extraParameters,
		usePrologue = usePrologue,
		prologueOptions = prologueOptions,
		completionCallback = completionCallback,
	}) then
		return
	end

	if GetFFlagInExperienceContainerScreenSizeReducer() and GetFFlagMoveAmpUpsellOffNavigateDown() then
		local props = {
			isInExperienceEntry = true,
			nameSpace = nameSpace,
			featureName = featureName,
			completionCallback = function(a, b)
				if root then
					root:render(nil)
				end
				if completionCallback then
					completionCallback(a, b)
				end
			end,
			recourseData = recourseData,
			entryPointEventCtx = entryPointEventCtx,
			extraParameters = extraParameters,
			usePrologue = usePrologue,
			prologueOptions = prologueOptions,
			displayOrder = displayOrder,
			onTopOfCoreBlur = onTopOfCoreBlur,
		}

		renderAmpWizard(props, client)
	else
		print("InExpAmpWizardController: OpenAmpWizardContainerInExp called without necessary flags")
	end
end

return { OpenAmpWizardContainerInExp = OpenAmpWizardContainerInExp }