local CloudClientOffer = script:FindFirstAncestor("CloudClientOffer")
local parent = CloudClientOffer.Parent

local CentralOverlay = require(parent.CentralOverlay)
local Signals = require(parent.Signals)
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType

local createCloudClientOffer = require(CloudClientOffer.createCloudClientOffer)

local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay

local function OpenCloudClientOfferSheet(data, p)
	return function(object)
		local flag = false
		local function closeThen(callback) -- 3 equivalent calls inferred from this helper
			return function()
				if flag then
					return
				end
				flag = true
				object:dispatch(CloseCentralOverlay())
				callback()
			end
		end

		local effect
		object:dispatch(SetCentralOverlay(CentralOverlayType.CloudClientOfferSheet, {
			offerKind = p.kind,
			onAccept = closeThen(data.accept), -- inferred equivalent call
			onDecline = closeThen(data.decline), -- inferred equivalent call
			onDismiss = closeThen(data.dismiss), -- inferred equivalent call
			onUnmount = function()
				if effect ~= nil then
					effect()
					effect = nil
				end
				if not flag then
					flag = true
					data.dismiss()
				end
			end,
		}))
		effect = Signals.createEffect(function(p)
			if data.getHeldOffer(p) == nil and not flag then
				flag = true
				object:dispatch(CloseCentralOverlay())
			end
		end)
	end
end

return OpenCloudClientOfferSheet