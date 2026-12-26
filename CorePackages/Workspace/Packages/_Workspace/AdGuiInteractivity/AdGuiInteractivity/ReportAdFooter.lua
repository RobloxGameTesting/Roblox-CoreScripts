local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)
local UIBlox = require(parent2.UIBlox)
local Interactable = UIBlox.Core.Control.Interactable
local LinkingProtocol = require(parent2.LinkingProtocol).LinkingProtocol

local RobloxTranslator = require(parent2.RobloxTranslator)
local text = RobloxTranslator:FormatByKey("CoreScripts.Ads.Label.IllegalContentReportingLink")

function ReportAdFooter(props)
	local default = LinkingProtocol.default
	local text2 = "https://www.roblox.com/illegal-content-reporting?contentURL="
		.. "https://create.roblox.com/store/asset/" .. props.assetId

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		UIPadding = Roact.createElement("UIPadding", { PaddingTop = UDim.new(0, 16) }),
		Border = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.8,
			LayoutOrder = 1,
		}),
		InteractableText = Roact.createElement(Interactable, {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			[Roact.Event.Activated] = function()
				default:openURL(text2)
			end,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			FooterText = Roact.createElement("TextLabel", {
				Text = text,
				TextColor3 = Color3.fromRGB(82, 173, 244),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				TextSize = 16,
				TextScaled = false,
				TextWrapped = false,
				AutomaticSize = Enum.AutomaticSize.XY,
				AnchorPoint = Vector2.new(0.5, 0.5),
			}, {
				UIPadding = Roact.createElement("UIPadding", { PaddingTop = UDim.new(0, 16) }),
			}),
		}),
	})
end

return ReportAdFooter