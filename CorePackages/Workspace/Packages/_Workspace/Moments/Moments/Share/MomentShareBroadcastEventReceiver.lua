local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local LocalizationService = game:GetService("LocalizationService")

local ExperienceService = require(parent.ExperienceService).ExperienceService
local React = require(parent.React)
local RobloxAppLocales = require(parent.RobloxAppLocales)
local setReplaceableToastMessage = require(parent.ToastRodux).Thunks.SetReplaceableToastMessage
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local listenForMomentShareBroadcast = require(script.Parent.listenForMomentShareBroadcast)

local function MomentShareBroadcastEventReceiver()
	local dispatch = useDispatch()

	React.useEffect(function()
		local flag = false
		local connection = ExperienceService:RegisterForExperienceJoin(function()
			flag = true
		end)
		local connection2 = ExperienceService:RegisterForExperienceLeave(function()
			flag = false
		end)

		local v
		local fn = listenForMomentShareBroadcast({
			localize = function(p: string)
				local v2 = v or RobloxAppLocales.Localization.new(LocalizationService.RobloxLocaleId)
				v = v2
				return v2:Format(p)
			end,
			showToast = function(toastMessage: string, flag: boolean)
				dispatch(setReplaceableToastMessage({ toastMessage = toastMessage, isLocalized = true }, flag))
			end,
			shouldIgnore = function()
				return flag
			end,
		})

		return function()
			fn()
			if connection then
				connection:Disconnect()
			end
			if connection2 then
				connection2:Disconnect()
			end
		end
	end, { dispatch })

	return nil
end

return MomentShareBroadcastEventReceiver