local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)

local Constants = require(script.Parent.Parent.Parent.Constants)

local CollapsibleSection = require(script.Parent.CollapsibleSection)

local VoiceDebugData = require(script.Parent.VoiceDebugData)

local udim = UDim.new(0.13, 0)
local udim_2 = UDim.new(0.11, 0)
local udim_3 = UDim.new(0.11, 0)
local udim_4 = UDim.new(0.12, 0)
local udim_5 = UDim.new(0.11, 0)
local udim_6 = UDim.new(0.14, 0)
local udim_7 = UDim.new(0.1, 0)
local udim_8 = UDim.new(0.09, 0)
local udim_9 = UDim.new(0.09, 0)

local sum = udim + udim_2
local sum2 = sum + udim_3
local sum3 = sum2 + udim_4
local sum4 = sum3 + udim_5
local sum5 = sum4 + udim_6
local sum6 = sum5 + udim_7
local sum7 = sum6 + udim_8

local TextBoxGray = Constants.Color.TextBoxGray

local function formatHexSsrc(audioSsrc: number?): string -- 1 equivalent call inferred from this helper
	if type(audioSsrc) ~= "number" or audioSsrc ~= audioSsrc or audioSsrc % 1 ~= 0 then
		return "—"
	end
	return string.format("0x%08X", audioSsrc)
end

local function formatOrDash(kind: string?): string -- 4 equivalent calls inferred from this helper
	if kind == nil or kind == "" then
		return "—"
	end
	return tostring(kind)
end

local function formatBool(flag: boolean?): string -- 3 equivalent calls inferred from this helper
	if type(flag) ~= "boolean" then
		return "—"
	end
	return flag and "Yes" or "No"
end

local function formatBitrate(subscription): string -- 1 equivalent call inferred from this helper
	if subscription.culled == true then
		return "—"
	end
	local incomingBitrateKbps = subscription.incomingBitrateKbps
	if type(incomingBitrateKbps) ~= "number" then
		return "—"
	end
	return string.format("%.2f kbps", incomingBitrateKbps)
end

local function formatCodec(subscription) -- 1 equivalent call inferred from this helper
	if subscription.culled == true then
		return "—"
	end
	return formatOrDash(subscription.codecName) -- inferred equivalent call
end

local function HeaderCell(props)
	return Roact.createElement("TextLabel", {
		Text = string.upper(props.text),
		Size = props.size,
		Position = props.pos,
		Font = Constants.Font.MainWindowHeader,
		TextSize = Constants.DefaultFontSize.MainWindowHeader,
		TextColor3 = Constants.Color.BorderGray,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
	})
end

local function SubscriptionsTable(props)
	local subscriptions = props.subscriptions or {}
	local layoutOrder = props.layoutOrder

	local children = {}
	for layoutOrder2, subscription in subscriptions do
		local culled = subscription.culled == true
		children["subscription" .. layoutOrder2] = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = layoutOrder2,
			BackgroundColor3 = TextBoxGray,
			BackgroundTransparency = if culled then 0.6 else 1,
			BorderSizePixel = 0,
		}, {
			AudioSsrc = Roact.createElement(CellLabel, {
				text = formatHexSsrc(subscription.audioSsrc), -- inferred equivalent call
				size = UDim2.new(udim, UDim.new(1, 0)),
				pos = UDim2.new(0, 0, 0, 0),
			}),
			FeedId = Roact.createElement(CellLabel, {
				text = formatOrDash(subscription.feedReferenceId), -- inferred equivalent call
				size = UDim2.new(udim_2, UDim.new(1, 0)),
				pos = UDim2.new(udim, UDim.new(0, 0)),
			}),
			UserId = Roact.createElement(CellLabel, {
				text = formatOrDash(subscription.userId), -- inferred equivalent call
				size = UDim2.new(udim_3, UDim.new(1, 0)),
				pos = UDim2.new(sum, UDim.new(0, 0)),
			}),
			AudioMid = Roact.createElement(CellLabel, {
				text = formatOrDash(subscription.audioMid), -- inferred equivalent call
				size = UDim2.new(udim_4, UDim.new(1, 0)),
				pos = UDim2.new(sum2, UDim.new(0, 0)),
				textTruncate = Enum.TextTruncate.AtEnd,
			}),
			Bitrate = Roact.createElement(CellLabel, {
				text = formatBitrate(subscription), -- inferred equivalent call
				size = UDim2.new(udim_5, UDim.new(1, 0)),
				pos = UDim2.new(sum3, UDim.new(0, 0)),
			}),
			Codec = Roact.createElement(CellLabel, {
				text = formatCodec(subscription), -- inferred equivalent call
				size = UDim2.new(udim_6, UDim.new(1, 0)),
				pos = UDim2.new(sum4, UDim.new(0, 0)),
				textTruncate = Enum.TextTruncate.AtEnd,
			}),
			Culled = Roact.createElement(CellLabel, {
				text = formatBool(subscription.culled), -- inferred equivalent call
				size = UDim2.new(udim_7, UDim.new(1, 0)),
				pos = UDim2.new(sum5, UDim.new(0, 0)),
			}),
			Muted = Roact.createElement(CellLabel, {
				text = formatBool(subscription.isMuted), -- inferred equivalent call
				size = UDim2.new(udim_8, UDim.new(1, 0)),
				pos = UDim2.new(sum6, UDim.new(0, 0)),
			}),
			MutedLocally = Roact.createElement(CellLabel, {
				text = formatBool(subscription.isMutedLocally), -- inferred equivalent call
				size = UDim2.new(udim_9, UDim.new(1, 0)),
				pos = UDim2.new(sum7, UDim.new(0, 0)),
			}),
		})
	end

	if next(children) == nil then
		children.placeholder = Roact.createElement(CellLabel, {
			text = "—",
			layoutOrder = 1,
			size = UDim2.new(1, 0, 0, 20),
			pos = UDim2.new(),
		})
	end

	local header = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 1,
		BackgroundTransparency = 1,
	}, {
		AudioSsrc = Roact.createElement(HeaderCell, {
			text = "Audio Ssrc",
			size = UDim2.new(udim, UDim.new(1, 0)),
			pos = UDim2.new(0, 0, 0, 0),
		}),
		FeedId = Roact.createElement(HeaderCell, {
			text = "Feed ID",
			size = UDim2.new(udim_2, UDim.new(1, 0)),
			pos = UDim2.new(udim, UDim.new(0, 0)),
		}),
		UserId = Roact.createElement(HeaderCell, {
			text = "User ID",
			size = UDim2.new(udim_3, UDim.new(1, 0)),
			pos = UDim2.new(sum, UDim.new(0, 0)),
		}),
		AudioMid = Roact.createElement(HeaderCell, {
			text = "Audio Mid",
			size = UDim2.new(udim_4, UDim.new(1, 0)),
			pos = UDim2.new(sum2, UDim.new(0, 0)),
		}),
		Bitrate = Roact.createElement(HeaderCell, {
			text = "Bitrate",
			size = UDim2.new(udim_5, UDim.new(1, 0)),
			pos = UDim2.new(sum3, UDim.new(0, 0)),
		}),
		Codec = Roact.createElement(HeaderCell, {
			text = "Codec",
			size = UDim2.new(udim_6, UDim.new(1, 0)),
			pos = UDim2.new(sum4, UDim.new(0, 0)),
		}),
		Culled = Roact.createElement(HeaderCell, {
			text = "Culled",
			size = UDim2.new(udim_7, UDim.new(1, 0)),
			pos = UDim2.new(sum5, UDim.new(0, 0)),
		}),
		Muted = Roact.createElement(HeaderCell, {
			text = "Muted",
			size = UDim2.new(udim_8, UDim.new(1, 0)),
			pos = UDim2.new(sum6, UDim.new(0, 0)),
		}),
		MutedLocally = Roact.createElement(HeaderCell, {
			text = "Muted Locally",
			size = UDim2.new(udim_9, UDim.new(1, 0)),
			pos = UDim2.new(sum7, UDim.new(0, 0)),
		}),
	})

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Header = header,
		Rows = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			BackgroundTransparency = 1,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Rows = Roact.createFragment(children),
		}),
	})
end

local function SubscriptionsPanel(props)
	local subscriptions = props.subscriptions
	local layoutOrder = props.layoutOrder

	return Roact.createElement(CollapsibleSection, {
		title = "Subscriptions",
		layoutOrder = layoutOrder,
	}, {
		Table = Roact.createElement(SubscriptionsTable, {
			subscriptions = subscriptions,
			layoutOrder = 1,
		}),
	})
end

return SubscriptionsPanel