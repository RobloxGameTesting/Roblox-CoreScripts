local PeopleService = script:FindFirstAncestor("PeopleService")
local parent = PeopleService.Parent

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local onPersonBlockButtonActivated = require(script.Parent.Parent.onPersonBlockButtonActivated)
local PeopleAnalyticsManager = require(script.Parent.Parent.Analytics.PeopleAnalyticsManager)
local FocusNavigationService = require(script.Parent.Parent.FocusNavigationService)
local SettingsHubService = require(script.Parent.SettingsHubService)

local function createPeopleBlockingModalManager()
	local localPlayer = Players.LocalPlayer

	local signal, fn = Signals.createSignal(false)
	local signal2, fn2 = Signals.createSignal(nil)

	local v

	local function closeModal() -- 2 equivalent calls inferred from this helper
		FocusNavigationService.setBlockingModalRestoreMode(true)
		fn(false)
		fn2(nil)
		ContextActionService:UnbindCoreAction("BlockingModalScreen")
	end

	local function openModal(p, p2, p3)
		FocusNavigationService.saveScrollPosition()

		local result = onPersonBlockButtonActivated(
			p,
			PeopleAnalyticsManager,
			localPlayer.UserId,
			p2,
			v,
			p3
		)

		function result.modalProps.closeModal()
			result.resolvePromise()
			closeModal() -- inferred equivalent call
		end

		fn2(result.modalProps)
		fn(true)

		return result.promise
	end

	local function getModalManager(p, p2)
		v = p2

		local function BlockingModalManager()
			local current = useSignalState(signal)

			local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
			local ref = React.useRef(false)

			local props = React.useMemo(function()
				return signal2(false)
			end, { current })

			React.useEffect(function()
				if current then
					ContextActionService:BindCoreAction(
						"BlockingModalScreen",
						function()
							closeModal() -- inferred equivalent call
						end,
						false,
						Enum.KeyCode.ButtonB,
						Enum.KeyCode.Escape
					)
				else
					ContextActionService:UnbindCoreAction("BlockingModalScreen")
				end

				return function()
					ContextActionService:UnbindCoreAction("BlockingModalScreen")
				end
			end, { current })

			React.useEffect(function()
				if ref.current and not current then
					local pageRef = SettingsHubService.pageRef()
					if focusNavigation and pageRef then
						focusNavigation:focusGuiObject(pageRef, true)
					end
				end

				ref.current = current
			end, { current, focusNavigation })

			if not current or not props then
				return nil
			end

			return React.createElement(p, props)
		end

		return BlockingModalManager
	end

	return {
		closeModal = closeModal,
		openModal = openModal,
		getModalManager = getModalManager,
	}
end

return createPeopleBlockingModalManager()