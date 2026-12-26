local AdService = game:GetService("AdService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)

local Foundation = require(parent2.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local UIBlox = require(parent2.UIBlox)

local AdsEuDsaPromptUI = require(script.Parent.AdsEuDsaPromptUI)

local RobloxTranslator = require(parent2.RobloxTranslator)

local function getBodyText(advertiserName, payerName)
	if advertiserName ~= "" and payerName == "" then
		return RobloxTranslator:FormatByKey("CoreScripts.Ads.Label.InExperienceDisclosureDynamic", {
			AdvertiserName = advertiserName,
		})
	end
	if advertiserName ~= "" and payerName ~= "" then
		return RobloxTranslator:FormatByKey("CoreScripts.Ads.Label.InExperienceDisclosureDynamicWithPayer", {
			AdvertiserName = advertiserName,
			PayerName = payerName,
		})
	end

	return RobloxTranslator:FormatByKey("CoreScripts.Ads.Label.InExperienceDisclosureStatic")
end

local AdsEuDsaPromptHandler = Roact.PureComponent:extend("AdsEuDsaPromptHandler")

function AdsEuDsaPromptHandler:init()
	self:setState({ enabled = false })
	self.savedSelectedCoreObject = nil

	self:setState({ bodyText = "" })

	AdService.ShowDynamicEudsaDisclosure:Connect(function(advertiserName, payerName)
		self:setState({
			bodyText = getBodyText(advertiserName, payerName),
		})
		self:showPrompt()
	end)
end

function AdsEuDsaPromptHandler:saveSelectedObject()
	self.savedSelectedCoreObject = GuiService.SelectedCoreObject
	GuiService.SelectedCoreObject = nil
end

function AdsEuDsaPromptHandler:restoreSelectedObject()
	if self.savedSelectedCoreObject == nil or self.savedSelectedCoreObject:IsDescendantOf(CoreGui) then
		GuiService.SelectedCoreObject = self.savedSelectedCoreObject
	end
end

function AdsEuDsaPromptHandler:showPrompt()
	self:saveSelectedObject()
	self:setState({ enabled = true })
end

function AdsEuDsaPromptHandler:hidePrompt()
	self:setState({ enabled = false })
	AdService:HideEudsaDisclosure()
	self:restoreSelectedObject()
end

function AdsEuDsaPromptHandler:render()
	if not self.state.enabled then
		return nil
	end

	local appStyleProvider = UIBlox.App.Style.AppStyleProvider
	local constants = UIBlox.App.Style.Constants
	local dark = ColorMode.Dark
	local gotham = constants.FontName.Gotham

	local v = {
		Dark = {
			themeName = dark,
			fontName = gotham,
		},
	}

	local prompt = Roact.createElement(AdsEuDsaPromptUI, {
		handler = self,
		bodyText = self.state.bodyText,
	})

	local element = Roact.createElement(
		"ScreenGui",
		{
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 15,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			AutoLocalize = false,
			Enabled = self.state.enabled,
		},
		Roact.createElement(appStyleProvider, { style = v.Dark }, {
			Frame = Roact.createElement("Frame", {
				Selectable = false,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
			}, {
				Prompt = prompt,
				ModalFix = Roact.createElement("ImageButton", {
					BackgroundTransparency = 0,
					Modal = true,
					Size = UDim2.new(0, 0, 0, 0),
				}),
			}),
		})
	)

	return element
end

return AdsEuDsaPromptHandler