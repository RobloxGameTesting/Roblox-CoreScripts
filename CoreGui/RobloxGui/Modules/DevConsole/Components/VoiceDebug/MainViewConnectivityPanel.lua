local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)

local Constants = require(script.Parent.Parent.Parent.Constants)

local IceCandidateParser = require(script.Parent.IceCandidateParser)
local CollapsibleSection = require(script.Parent.CollapsibleSection)

local VoiceDebugData = require(script.Parent.VoiceDebugData)

local GetFFlagVoiceDebugConsoleV2 = require(script.Parent.GetFFlagVoiceDebugConsoleV2)

local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local udim = UDim.new(0.55, 0)
local udim_2 = UDim.new(0.25, 0)
local udim_3 = UDim.new(0.2, 0)
local udim_4 = UDim.new(0.4, 0)
local udim_5 = UDim.new(0.3, 0)

local HoverGreen = Constants.Color.HoverGreen
local WarningYellow = Constants.Color.WarningYellow
local ErrorRed = Constants.Color.ErrorRed
local UnselectedGray = Constants.Color.UnselectedGray

local set = { complete = true, completed = true, connected = true, stable = true }
local set2 = { checking = true, connecting = true, new = true }
local set3 = {
	failed = true,
	disconnected = true,
	closed = true,
}

local dict = {
	host = { background = Color3.fromRGB(13, 39, 64), text = Color3.fromRGB(95, 184, 255) },
	srflx = { background = Color3.fromRGB(42, 26, 48), text = Color3.fromRGB(176, 122, 240) },
	relay = { background = Color3.fromRGB(42, 32, 16), text = Color3.fromRGB(224, 176, 64) },
	prflx = { background = Color3.fromRGB(16, 42, 32), text = Color3.fromRGB(96, 200, 160) },
}
local colors = { background = Color3.fromRGB(28, 28, 28), text = Color3.fromRGB(107, 111, 117) }

local udim_6 = UDim.new(0.17, 0)
local udim_7 = UDim.new(0.14, 0)
local udim_8 = UDim.new(0.25, 0)
local udim_9 = UDim.new(0.14, 0)
local udim_10 = UDim.new(0.17, 0)
local udim_11 = UDim.new(0.13, 0)

local function richTextEscape(text: string) -- 3 equivalent calls inferred from this helper
	return (string.gsub(text, "[<>&\"']", {
		["<"] = "&lt;",
		[">"] = "&gt;",
		["&"] = "&amp;",
		['"'] = "&quot;",
		["'"] = "&apos;",
	}))
end

local function GroupHeader(props)
	local richTextEscape2 = richTextEscape(props.title) -- inferred equivalent call
	local subtitle = props.subtitle

	local text = string.format("<b>%s</b>", richTextEscape2)
	if subtitle then
		text ..= string.format('  <font color="#%s">%s</font>', "B8B8B8", richTextEscape(subtitle)) -- inferred equivalent call
	end

	return Roact.createElement(CellLabel, {
		text = text,
		richText = true,
		layoutOrder = props.layoutOrder,
		size = UDim2.new(1, 0, 0, 20),
		pos = UDim2.new(),
	})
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

local function formatLegState(kind: string?): string? -- 8 equivalent calls inferred from this helper
	if kind == nil or kind == "" then
		return "—"
	end
	return kind
end

local function statusDotColor(key: string?) -- 2 equivalent calls inferred from this helper
	if key ~= nil then
		if set[key] then
			return HoverGreen
		elseif set2[key] then
			return WarningYellow
		elseif set3[key] then
			return ErrorRed
		end
	end
	return UnselectedGray
end

local function isAlertColor(color: Color3?): boolean -- 2 equivalent calls inferred from this helper
	return color == WarningYellow or color == ErrorRed
end

local function LegCell(props)
	local color = props.color
	local text = props.text
	local size = props.size
	local pos = props.pos
	local xOffset = if color then 12 else 0
	return Roact.createElement("Frame", {
		Size = size,
		Position = pos,
		BackgroundTransparency = 1,
	}, {
		Dot = color and Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(0, 7, 0, 7),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}) or nil,

		Value = Roact.createElement(CellLabel, {
			text = text,
			size = UDim2.new(1, -xOffset, 1, 0),
			pos = UDim2.new(0, xOffset, 0, 0),
		}),
	})
end

local function formatSelectedCandidatePair(kind: string?, kind2: string?, kind3: string?): string?
	if kind == nil or kind == "" or kind2 == nil or kind2 == "" then
		return nil
	end
	if kind3 and kind3 ~= "" then
		return string.format("%s ↔ %s (%s)", kind, kind2, kind3)
	end
	return string.format("%s ↔ %s", kind, kind2)
end

local function TransportStateTable(props)
	local connectivity = props.connectivity or {}
	local layoutOrder = props.layoutOrder
	local fFlagVoiceDebugConsoleV2 = GetFFlagVoiceDebugConsoleV2()

	local list = {
		{
			label = "ICE gathering",
			publish = connectivity.iceGatheringStatePublish,
			subscribe = connectivity.iceGatheringStateSubscribe,
		},
		{
			label = "ICE connection",
			publish = connectivity.iceConnectionStatePublish,
			subscribe = connectivity.iceConnectionStateSubscribe,
		},
		{
			label = "Signaling",
			publish = connectivity.signalingStatePublish,
			subscribe = connectivity.signalingStateSubscribe,
		},
	}

	local children = {}
	for layoutOrder2, item in list do
		local color = fFlagVoiceDebugConsoleV2 and statusDotColor(item.publish) or nil -- inferred equivalent call
		local color2 = fFlagVoiceDebugConsoleV2 and statusDotColor(item.subscribe) or nil -- inferred equivalent call
		local alertColor = fFlagVoiceDebugConsoleV2 and (isAlertColor(color) or isAlertColor(color2)) -- inferred equivalent call
		children["row" .. layoutOrder2] = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = layoutOrder2,
			BackgroundTransparency = 1,
		}, {
			Accent = fFlagVoiceDebugConsoleV2 and Roact.createElement("Frame", {
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(0, 2, 1, 0),
				BackgroundColor3 = Constants.Color.WarningYellow,
				BackgroundTransparency = if alertColor then 0 else 1,
				BorderSizePixel = 0,
			}) or nil,

			Label = Roact.createElement(CellLabel, {
				text = item.label,
				size = UDim2.new(udim_4, UDim.new(1, 0)),
				pos = UDim2.new(0, 0, 0, 0),
				textTruncate = Enum.TextTruncate.AtEnd,
			}),
			Publish = Roact.createElement(LegCell, {
				text = formatLegState(item.publish), -- inferred equivalent call
				color = color,
				size = UDim2.new(udim_5, UDim.new(1, 0)),
				pos = UDim2.new(udim_4, UDim.new(0, 0)),
			}),
			Subscribe = Roact.createElement(LegCell, {
				text = formatLegState(item.subscribe), -- inferred equivalent call
				color = color2,
				size = UDim2.new(udim_5, UDim.new(1, 0)),
				pos = UDim2.new(udim_4 + udim_5, UDim.new(0, 0)),
			}),
		})
	end

	local rebootCount = connectivity.rebootCount and tostring(connectivity.rebootCount) or nil
	children.restartRow = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = #list + 1,
		BackgroundTransparency = 1,
	}, {
		Label = Roact.createElement(CellLabel, {
			text = "ICE restarts (this session)",
			size = UDim2.new(udim_4, UDim.new(1, 0)),
			pos = UDim2.new(0, 0, 0, 0),
			textTruncate = Enum.TextTruncate.AtEnd,
		}),
		Publish = Roact.createElement(LegCell, {
			text = formatLegState(rebootCount), -- inferred equivalent call
			size = UDim2.new(udim_5, UDim.new(1, 0)),
			pos = UDim2.new(udim_4, UDim.new(0, 0)),
		}),
		Subscribe = Roact.createElement(LegCell, {
			text = formatLegState(rebootCount), -- inferred equivalent call
			size = UDim2.new(udim_5, UDim.new(1, 0)),
			pos = UDim2.new(udim_4 + udim_5, UDim.new(0, 0)),
		}),
	})

	local text
	if connectivity.timeToConnectedMs and connectivity.timeToConnectedMs > 0 then
		text = string.format("%.0f ms", connectivity.timeToConnectedMs)
	end
	children.timeToConnectedRow = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = #list + 2,
		BackgroundTransparency = 1,
	}, {
		Label = Roact.createElement(CellLabel, {
			text = "Time to connected",
			size = UDim2.new(udim_4, UDim.new(1, 0)),
			pos = UDim2.new(0, 0, 0, 0),
			textTruncate = Enum.TextTruncate.AtEnd,
		}),
		Publish = Roact.createElement(LegCell, {
			text = formatLegState(text), -- inferred equivalent call
			size = UDim2.new(udim_5, UDim.new(1, 0)),
			pos = UDim2.new(udim_4, UDim.new(0, 0)),
		}),
		Subscribe = Roact.createElement(LegCell, {
			text = formatLegState(text), -- inferred equivalent call
			size = UDim2.new(udim_5, UDim.new(1, 0)),
			pos = UDim2.new(udim_4 + udim_5, UDim.new(0, 0)),
		}),
	})

	local formatted = formatSelectedCandidatePair(
		connectivity.selectedCandidatePairLocalTypePublish,
		connectivity.selectedCandidatePairRemoteTypePublish,
		connectivity.selectedCandidatePairLocalProtocolPublish
	)
	local formatted2 = formatSelectedCandidatePair(
		connectivity.selectedCandidatePairLocalTypeSubscribe,
		connectivity.selectedCandidatePairRemoteTypeSubscribe,
		connectivity.selectedCandidatePairLocalProtocolSubscribe
	)
	children.selectedCandidatePairRow = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = #list + 3,
		BackgroundTransparency = 1,
	}, {
		Label = Roact.createElement(CellLabel, {
			text = "Selected candidate pair",
			size = UDim2.new(udim_4, UDim.new(1, 0)),
			pos = UDim2.new(0, 0, 0, 0),
			textTruncate = Enum.TextTruncate.AtEnd,
		}),
		Publish = Roact.createElement(LegCell, {
			text = formatLegState(formatted), -- inferred equivalent call
			size = UDim2.new(udim_5, UDim.new(1, 0)),
			pos = UDim2.new(udim_4, UDim.new(0, 0)),
		}),
		Subscribe = Roact.createElement(LegCell, {
			text = formatLegState(formatted2), -- inferred equivalent call
			size = UDim2.new(udim_5, UDim.new(1, 0)),
			pos = UDim2.new(udim_4 + udim_5, UDim.new(0, 0)),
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
		Title = fFlagVoiceDebugConsoleV2 and Roact.createElement(GroupHeader, {
			title = "Transport state",
			subtitle = "publish / subscribe compared",
			layoutOrder = 1,
		}) or Roact.createElement(CellLabel, {
			text = "Transport state",
			bold = true,
			layoutOrder = 1,
			size = UDim2.new(1, 0, 0, 20),
			pos = UDim2.new(),
		}),
		Header = Roact.createElement(
			"Frame",
			{
				Size = UDim2.new(1, 0, 0, 20),
				LayoutOrder = 2,
				BackgroundTransparency = 1,
			},
			if fFlagVoiceDebugConsoleV2 then {
				Label = Roact.createElement(CellLabel, {
					text = "",
					size = UDim2.new(udim_4, UDim.new(1, 0)),
					pos = UDim2.new(0, 0, 0, 0),
				}),
				Publish = Roact.createElement(HeaderCell, {
					text = "Publish",
					size = UDim2.new(udim_5, UDim.new(1, 0)),
					pos = UDim2.new(udim_4, UDim.new(0, 0)),
				}),
				Subscribe = Roact.createElement(HeaderCell, {
					text = "Subscribe",
					size = UDim2.new(udim_5, UDim.new(1, 0)),
					pos = UDim2.new(udim_4 + udim_5, UDim.new(0, 0)),
				}),
			} else {
				Label = Roact.createElement(CellLabel, {
					text = "",
					size = UDim2.new(udim_4, UDim.new(1, 0)),
					pos = UDim2.new(0, 0, 0, 0),
				}),
				Publish = Roact.createElement(CellLabel, {
					text = "PUBLISH",
					bold = true,
					size = UDim2.new(udim_5, UDim.new(1, 0)),
					pos = UDim2.new(udim_4, UDim.new(0, 0)),
				}),
				Subscribe = Roact.createElement(CellLabel, {
					text = "SUBSCRIBE",
					bold = true,
					size = UDim2.new(udim_5, UDim.new(1, 0)),
					pos = UDim2.new(udim_4 + udim_5, UDim.new(0, 0)),
				}),
			}
		),
		Rows = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 3,
			BackgroundTransparency = 1,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Rows = Roact.createFragment(children),
		}),
	})
end

local function formatMLineIndex(candidate): string -- 2 equivalent calls inferred from this helper
	local sdpMLineIndex = candidate.sdpMLineIndex
	if sdpMLineIndex == nil then
		return "—"
	end
	return tostring(sdpMLineIndex)
end

local function formatOrDash(kind: string?): string? -- 5 equivalent calls inferred from this helper
	if kind == nil or kind == "" then
		return "—"
	end
	return kind
end

local function TypePill(props)
	local candidateType = props.candidateType
	local v = candidateType and dict[candidateType] or colors

	return Roact.createElement("Frame", {
		Size = props.size,
		Position = props.pos,
		BackgroundTransparency = 1,
	}, {
		Pill = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(0, 0, 0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = v.background,
			BorderSizePixel = 0,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Padding = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 7),
				PaddingRight = UDim.new(0, 7),
			}),
			Label = Roact.createElement("TextLabel", {
				Text = formatOrDash(candidateType), -- inferred equivalent call
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Font = Constants.Font.MainWindow,
				TextSize = Constants.DefaultFontSize.MainWindow - 2,
				TextColor3 = v.text,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1,
			}),
		}),
	})
end

local byCandidate = {}
local function parseIceCandidateCached(candidate: string?) -- 1 equivalent call inferred from this helper
	if not candidate then
		return IceCandidateParser(candidate)
	end
	local v = byCandidate[candidate]
	if v == nil then
		v = IceCandidateParser(candidate)
		byCandidate[candidate] = v
	end
	return v
end

local function CandidateTable(props)
	local title = props.title
	local candidates = props.candidates or {}
	local layoutOrder = props.layoutOrder
	local fFlagVoiceDebugConsoleV2 = GetFFlagVoiceDebugConsoleV2()

	local children = {}
	for layoutOrder2, candidate in candidates do
		if fFlagVoiceDebugConsoleV2 then
			local iceCandidateCached = parseIceCandidateCached(candidate.candidate) -- inferred equivalent call
			children["candidate" .. layoutOrder2] = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 20),
				LayoutOrder = layoutOrder2,
				BackgroundTransparency = 1,
			}, {
				Type = Roact.createElement(TypePill, {
					candidateType = iceCandidateCached.candidateType,
					size = UDim2.new(udim_6, UDim.new(1, 0)),
					pos = UDim2.new(0, 0, 0, 0),
				}),
				Proto = Roact.createElement(CellLabel, {
					text = formatOrDash(iceCandidateCached.protocol), -- inferred equivalent call
					size = UDim2.new(udim_7, UDim.new(1, 0)),
					pos = UDim2.new(udim_6, UDim.new(0, 0)),
				}),
				Priority = Roact.createElement(CellLabel, {
					text = formatOrDash(iceCandidateCached.priority), -- inferred equivalent call
					size = UDim2.new(udim_8, UDim.new(1, 0)),
					pos = UDim2.new(udim_6 + udim_7, UDim.new(0, 0)),
				}),
				Comp = Roact.createElement(CellLabel, {
					text = formatOrDash(iceCandidateCached.component), -- inferred equivalent call
					size = UDim2.new(udim_9, UDim.new(1, 0)),
					pos = UDim2.new(udim_6 + udim_7 + udim_8, UDim.new(0, 0)),
				}),
				Mid = Roact.createElement(CellLabel, {
					text = formatOrDash(candidate.sdpMid), -- inferred equivalent call
					size = UDim2.new(udim_10, UDim.new(1, 0)),
					pos = UDim2.new(
						udim_6 + udim_7 + udim_8 + udim_9,
						UDim.new(0, 0)
					),
					textTruncate = Enum.TextTruncate.AtEnd,
				}),
				Idx = Roact.createElement(CellLabel, {
					text = formatMLineIndex(candidate), -- inferred equivalent call
					size = UDim2.new(udim_11, UDim.new(1, 0)),
					pos = UDim2.new(
						udim_6 + udim_7 + udim_8 + udim_9 + udim_10,
						UDim.new(0, 0)
					),
				}),
			})
		else
			children["candidate" .. layoutOrder2] = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 20),
				LayoutOrder = layoutOrder2,
				BackgroundTransparency = 1,
			}, {
				Candidate = Roact.createElement(CellLabel, {
					text = candidate.candidate,
					size = UDim2.new(udim, UDim.new(1, 0)),
					pos = UDim2.new(0, 0, 0, 0),
					textTruncate = Enum.TextTruncate.AtEnd,
				}),
				SdpMid = Roact.createElement(CellLabel, {
					text = candidate.sdpMid,
					size = UDim2.new(udim_2, UDim.new(1, 0)),
					pos = UDim2.new(udim, UDim.new(0, 0)),
					textTruncate = Enum.TextTruncate.AtEnd,
				}),
				SdpMLineIndex = Roact.createElement(CellLabel, {
					text = formatMLineIndex(candidate), -- inferred equivalent call
					size = UDim2.new(udim_3, UDim.new(1, 0)),
					pos = UDim2.new(udim + udim_2, UDim.new(0, 0)),
				}),
			})
		end
	end

	if next(children) == nil then
		children.placeholder = Roact.createElement(CellLabel, {
			text = "—",
			layoutOrder = 1,
			size = UDim2.new(1, 0, 0, 20),
			pos = UDim2.new(),
		})
	end

	local header
	if fFlagVoiceDebugConsoleV2 then
		header = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = 2,
			BackgroundTransparency = 1,
		}, {
			Type = Roact.createElement(HeaderCell, {
				text = "Type",
				size = UDim2.new(udim_6, UDim.new(1, 0)),
				pos = UDim2.new(0, 0, 0, 0),
			}),
			Proto = Roact.createElement(HeaderCell, {
				text = "Proto",
				size = UDim2.new(udim_7, UDim.new(1, 0)),
				pos = UDim2.new(udim_6, UDim.new(0, 0)),
			}),
			Priority = Roact.createElement(HeaderCell, {
				text = "Priority",
				size = UDim2.new(udim_8, UDim.new(1, 0)),
				pos = UDim2.new(udim_6 + udim_7, UDim.new(0, 0)),
			}),
			Comp = Roact.createElement(HeaderCell, {
				text = "Comp",
				size = UDim2.new(udim_9, UDim.new(1, 0)),
				pos = UDim2.new(udim_6 + udim_7 + udim_8, UDim.new(0, 0)),
			}),
			Mid = Roact.createElement(HeaderCell, {
				text = "Mid",
				size = UDim2.new(udim_10, UDim.new(1, 0)),
				pos = UDim2.new(
					udim_6 + udim_7 + udim_8 + udim_9,
					UDim.new(0, 0)
				),
			}),
			Idx = Roact.createElement(HeaderCell, {
				text = "Idx",
				size = UDim2.new(udim_11, UDim.new(1, 0)),
				pos = UDim2.new(
					udim_6 + udim_7 + udim_8 + udim_9 + udim_10,
					UDim.new(0, 0)
				),
			}),
		})
	else
		header = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = 2,
			BackgroundTransparency = 1,
		}, {
			Candidate = Roact.createElement(CellLabel, {
				text = "CANDIDATE",
				bold = true,
				size = UDim2.new(udim, UDim.new(1, 0)),
				pos = UDim2.new(0, 0, 0, 0),
			}),
			SdpMid = Roact.createElement(CellLabel, {
				text = "SDP MID",
				bold = true,
				size = UDim2.new(udim_2, UDim.new(1, 0)),
				pos = UDim2.new(udim, UDim.new(0, 0)),
			}),
			SdpMLineIndex = Roact.createElement(CellLabel, {
				text = "SDP MLINE INDEX",
				bold = true,
				size = UDim2.new(udim_3, UDim.new(1, 0)),
				pos = UDim2.new(udim + udim_2, UDim.new(0, 0)),
			}),
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Title = fFlagVoiceDebugConsoleV2 and Roact.createElement(GroupHeader, {
			title = title,
			subtitle = string.format("%d local", #candidates),
			layoutOrder = 1,
		}) or Roact.createElement(CellLabel, {
			text = title,
			bold = true,
			layoutOrder = 1,
			size = UDim2.new(1, 0, 0, 20),
			pos = UDim2.new(),
		}),
		Header = header,
		Rows = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 3,
			BackgroundTransparency = 1,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Rows = Roact.createFragment(children),
		}),
	})
end

local function toRichTextSdp(sdp: string?) -- 1 equivalent call inferred from this helper
	if sdp == nil then
		return nil
	end

	return (string.gsub(
		richTextEscape(sdp), -- inferred equivalent call
		"redacted",
		string.format('<font color="#%s">redacted</font>', "6B6F75")
	))
end

local SdpSection = Roact.PureComponent:extend("SdpSection")

function SdpSection:init()
	self.state = { expanded = false }

	function self.onButtonPress()
		self:setState(function(p)
			return {
				expanded = not p.expanded,
			}
		end)
	end
end

function SdpSection:render()
	local label = self.props.label

	local sdp = self.props.sdp
	local layoutOrder = self.props.layoutOrder
	local fFlagVoiceDebugConsoleV2 = GetFFlagVoiceDebugConsoleV2()
	local isExpandable = sdp ~= nil and sdp ~= ""
	local text = fFlagVoiceDebugConsoleV2 and isExpandable and toRichTextSdp(sdp) or sdp -- inferred equivalent call
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		Button = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, 20),
			isExpanded = self.state.expanded,
			isExpandable = isExpandable,
			hideLines = true,
			onButtonPress = isExpandable and self.onButtonPress or nil,
			layoutOrder = 1,
		}, {
			Label = Roact.createElement(CellLabel, {
				text = isExpandable and label or string.format("%s: —", label),
				size = UDim2.new(1, -20, 1, 0),
				pos = UDim2.new(0, 20, 0, 0),
			}),
		}),

		Content = isExpandable and self.state.expanded and Roact.createElement("TextLabel", {
			Text = text,
			RichText = fFlagVoiceDebugConsoleV2,
			TextSize = fFlagVoiceDebugConsoleV2 and Constants.DefaultFontSize.MainWindow - 3
				or Constants.DefaultFontSize.MainWindow,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			Font = Constants.Font.MainWindow,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.new(1, -20, 0, 0),
			Position = UDim2.new(0, 20, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}) or nil,
	})
end

local function ConnectivityPanel(props)
	local connectivity = props.connectivity or {}
	local layoutOrder = props.layoutOrder
	local fFlagVoiceDebugConsoleV2 = GetFFlagVoiceDebugConsoleV2()

	local children = {
		TransportState = fFlagVoiceDebugConsoleV2 and Roact.createElement(TransportStateTable, {
			connectivity = connectivity,
			layoutOrder = 1,
		}) or nil,

		PublishCandidates = Roact.createElement(CandidateTable, {
			title = "Publish ICE candidates",
			candidates = connectivity.icePublishCandidates,
			layoutOrder = 2,
		}),

		SubscribeCandidates = Roact.createElement(CandidateTable, {
			title = "Subscribe ICE candidates",
			candidates = connectivity.iceSubscribeCandidates,
			layoutOrder = 3,
		}),

		SessionDescriptionsHeader = fFlagVoiceDebugConsoleV2 and Roact.createElement(GroupHeader, {
			title = "Session descriptions",
			subtitle = "addresses redacted",
			layoutOrder = 4,
		}) or nil,

		PublishOffer = Roact.createElement(SdpSection, {
			label = "Publish offer",
			sdp = connectivity.sdpPublishOffer,
			layoutOrder = 5,
		}),

		PublishRemoteAnswer = Roact.createElement(SdpSection, {
			label = "Publish remote answer",
			sdp = connectivity.sdpPublishRemoteAnswer,
			layoutOrder = 6,
		}),

		SubscribeRemoteOffer = Roact.createElement(SdpSection, {
			label = "Subscribe remote offer",
			sdp = connectivity.sdpSubscribeRemoteOffer,
			layoutOrder = 7,
		}),

		SubscribeAnswer = Roact.createElement(SdpSection, {
			label = "Subscribe answer",
			sdp = connectivity.sdpSubscribeAnswer,
			layoutOrder = 8,
		}),
	}

	if fFlagVoiceDebugConsoleV2 then
		return Roact.createElement(CollapsibleSection, {
			title = "Connectivity",
			layoutOrder = layoutOrder,
		}, children)
	end

	children.UIListLayout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, MainRowPadding),
	})
	children.SectionHeader = Roact.createElement(CellLabel, {
		text = "CONNECTIVITY",
		bold = true,
		layoutOrder = 0,
		size = UDim2.new(1, 0, 0, 20),
		pos = UDim2.new(),
	})

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, children)
end

return ConnectivityPanel