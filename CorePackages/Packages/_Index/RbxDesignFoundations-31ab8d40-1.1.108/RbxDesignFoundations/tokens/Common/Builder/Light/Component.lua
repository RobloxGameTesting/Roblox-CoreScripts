return function(x)
	return {
		VerticalTile = {
			Base = {
				Container = {
					Background = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0,
					},
					BorderWidth = 1 * x,
					BorderColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0.8,
					},
					DropShadow = {
						X = 0,
						Y = 4 * x,
						Blur = 8 * x,
						Color = {
							Color3 = Color3.new(0, 0, 0),
							Transparency = 0.7,
						},
					},
					BorderRadius = {
						LeadingTop = 8 * x,
						TrailingTop = 8 * x,
						TrailingBottom = 8 * x,
						LeadingBottom = 8 * x,
					},
				},
				ContentTop = {
					Spacing = {
						Top = 0,
						Trailing = 0,
						Bottom = 0,
						Leading = 0,
					},
				},
				ContentBottom = {
					Spacing = {
						Top = 8 * x,
						Trailing = 8 * x,
						Bottom = 8 * x,
						Leading = 8 * x,
					},
				},
			},
		},
		PlayerTileSmall = {
			Base = {
				Container = {
					Gap = 8 * x,
					Spacing = {
						Top = 8 * x,
						Trailing = 8 * x,
						Bottom = 8 * x,
						Leading = 8 * x,
					},
				},
				Image = {
					Size = 96 * x,
					BackgroundColor = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0,
					},
					BorderColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0.8,
					},
					BorderRadius = 9999,
					BorderWidth = 3 * x,
				},
				Status = {
					Size = 16 * x,
					BackgroundColor = {
						Color3 = Color3.new(0, 0.70588, 0.42745),
						Transparency = 0,
					},
					BorderColor = {
						Color3 = Color3.new(0.94902, 0.95686, 0.96078),
						Transparency = 0,
					},
					BorderWidth = 2.5 * x,
				},
				Content = {
					Gap = 2 * x,
					Typography = {
						Font = Enum.Font.BuilderSansMedium,
						FontSize = 15.12 * x,
						LineHeight = 1.032,
						LetterSpacing = 0.01,
					},
					ContentColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0,
					},
				},
				Icon = {
					Size = 16 * x,
				},
				Presence = {
					ContentColor = {
						Color3 = Color3.new(0.37647, 0.38039, 0.38431),
						Transparency = 0,
					},
				},
			},
		},
		Facepile = {
			Container = {
				Gap = 4 * x,
			},
			FaceGroup = {
				Gap = -6 * x,
			},
			Face = {
				BackgroundColor = {
					Color3 = Color3.new(0.37647, 0.38039, 0.38431),
					Transparency = 0,
				},
				BorderWidth = 2 * x,
				BorderColor = {
					Color3 = Color3.new(1, 1, 1),
					Transparency = 0,
				},
				BorderRadius = 9999,
				Width = 16 * x,
				Height = 16 * x,
			},
			Badge = {
				BackgroundColor = {
					Color3 = Color3.new(0, 0.70588, 0.42745),
					Transparency = 0,
				},
				BorderWidth = 2 * x,
				BorderColor = {
					Color3 = Color3.new(1, 1, 1),
					Transparency = 0,
				},
				BorderRadius = 9999,
				Spacing = 4 * x,
				Height = 16 * x,
				MinWidth = 16 * x,
				ContentColor = {
					Color3 = Color3.new(1, 1, 1),
					Transparency = 0,
				},
				Typography = {
					Font = Enum.Font.BuilderSansMedium,
					FontSize = 12.6 * x,
					LineHeight = 1.111,
					LetterSpacing = 0.01,
				},
			},
			Label = {
				ContentColor = {
					Color3 = Color3.new(0, 0, 0),
					Transparency = 0.4,
				},
				Typography = {
					Font = Enum.Font.BuilderSans,
					FontSize = 15.12 * x,
					LineHeight = 1.032,
					LetterSpacing = 0,
				},
			},
		},
		ControllerBar = {
			BackgroundColor = {
				Color3 = Color3.new(0, 0, 0),
				Transparency = 0.9,
			},
			BorderRadius = {
				LeadingTop = 9999,
				TrailingTop = 9999,
				TrailingBottom = 9999,
				LeadingBottom = 9999,
			},
			Spacing = {
				Top = 8 * x,
				Trailing = 12 * x,
				Bottom = 8 * x,
				Leading = 12 * x,
			},
			Gap = 16 * x,
		},
		ControllerBarShortcut = {
			Container = {
				Gap = 4 * x,
				ContentColor = {
					Color3 = Color3.new(0.22353, 0.23137, 0.23922),
					Transparency = 0,
				},
			},
			Icon = {
				Size = 36 * x,
			},
			Label = {
				Typography = {
					Font = Enum.Font.BuilderSansMedium,
					FontSize = 15.12 * x,
					LineHeight = 1.032,
					LetterSpacing = 0.01,
				},
			},
		},
		SelectionCursor = {
			BorderWidth = 2 * x,
			Offset = 6 * x,
			Inset = 0,
			Gradient = {
				Start = {
					Color3 = Color3.new(0.74118, 0.7451, 0.7451),
					Transparency = 0,
				},
				End = {
					Color3 = Color3.new(0.74118, 0.7451, 0.7451),
					Transparency = 0,
				},
			},
		},
		StateLayer = {
			Base = {
				BorderWidth = 1 * x,
			},
			Standard = {
				Initialize = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Default = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Hover = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.88,
					},
				},
				Pressed = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.8,
					},
				},
				Selected = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				SelectedPressed = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.8,
					},
				},
				Disabled = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
			},
			Lighten = {
				Initialize = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Default = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Hover = {
					Color = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0.88,
					},
				},
				Pressed = {
					Color = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0.8,
					},
				},
				Selected = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				SelectedPressed = {
					Color = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0.8,
					},
				},
				Disabled = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
			},
			Inverse = {
				Initialize = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Default = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Hover = {
					Color = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0.88,
					},
				},
				Pressed = {
					Color = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0.8,
					},
				},
				Selected = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				SelectedPressed = {
					Color = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0.8,
					},
				},
				Disabled = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
			},
			Darken = {
				Initialize = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Default = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				Hover = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.88,
					},
				},
				Pressed = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.8,
					},
				},
				Selected = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
				SelectedPressed = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.8,
					},
				},
				Disabled = {
					Color = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 1,
					},
				},
			},
		},
		MenuCell = {
			Base = {
				Container = {
					Height = 56 * x,
					ContentColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0,
					},
					BackgroundColor = {
						Color3 = Color3.new(1, 1, 1),
						Transparency = 0,
					},
					BorderColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0.8,
					},
					BorderRadius = {
						TopLeading = 0,
						TopTrailing = 0,
						BottomTrailing = 0,
						BottomLeading = 0,
					},
					BorderWidth = 0,

					Spacing = {
						Top = 0,
						Trailing = 12 * x,
						Bottom = 0,
						Leading = 12 * x,
					},
				},
				IconFrame = {
					Size = 32 * x,
				},
				TextFrame = {
					Spacing = {
						Top = 0,
						Trailing = 12 * x,
						Bottom = 0,
						Leading = 12 * x,
					},
				},
				Text = {
					Typography = {
						Font = Enum.Font.BuilderSansBold,
						FontSize = 20.16 * x,
						LineHeight = 1.111,
						LetterSpacing = 0,
					},
				},
				CheckFrame = {
					Size = 32 * x,
				},
			},
			Divider = {
				Container = {
					BorderWidth = 1 * x,
				},
			},
			Disabled = {
				Container = {
					ContentColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0.5,
					},
				},
			},
			HasRoundBottom = {
				Container = {
					BorderRadius = {
						BottomTrailing = 8 * x,
						BottomLeading = 8 * x,
					},
				},
			},
			HasRoundTop = {
				Container = {
					BorderRadius = {
						TopLeading = 8 * x,
						TopTrailing = 8 * x,
					},
				},
			},
		},
		BaseMenu = {
			BorderRadius = 8 * x,
			BackgroundColor = {
				Color3 = Color3.new(1, 1, 1),
				Transparency = 0,
			},
		},
		StatGroup = {
			Gap = 8 * x,
		},
		StatItem = {
			Container = {
				Gap = 2 * x,
				ContentColor = {
					Color3 = Color3.new(0, 0, 0),
					Transparency = 0.4,
				},
			},
			Icon = {
				Size = 16 * x,
			},
			Label = {
				Typography = {
					Font = Enum.Font.BuilderSans,
					FontSize = 15.12 * x,
					LineHeight = 1.032,
					LetterSpacing = 0,
				},
			},
		},
		MediaTile = {
			Container = {
				BorderRadius = 8 * x,
			},
			Icon = {
				Size = 36 * x,
			},
		},
		StatWidget = {
			Container = {
				Gap = 8 * x,
				ContentColor = {
					Color3 = Color3.new(0.22353, 0.23137, 0.23922),
					Transparency = 0,
				},
			},
			Icon = {
				Size = 48 * x,
			},
			DataGroup = { Gap = 0 },
			Data = {
				Typography = {
					Font = Enum.Font.BuilderSansBold,
					FontSize = 35.28 * x,
					LineHeight = 1.032,
					LetterSpacing = -0.01,
				},
			},
			Label = {
				Typography = {
					Font = Enum.Font.BuilderSansBold,
					FontSize = 20.16 * x,
					LineHeight = 1.111,
					LetterSpacing = 0,
				},
			},
		},
		RateCount = {
			Container = {
				Spacing = 8 * x,
				Gap = 8 * x,
				BorderRadius = 8 * x,
				BackgroundColor = {
					Color3 = Color3.new(0, 0, 0),
					Transparency = 0.7,
				},
			},
			ButtonGroup = {
				Gap = 8 * x,
			},
		},
		PlayerCount = {
			Container = {
				Spacing = 8 * x,
				BorderRadius = 0,
				BackgroundColor = {
					Color3 = Color3.new(0, 0, 0),
					Transparency = 1,
				},
			},
		},
		VerticalScrollView = {
			Base = {
				Handle = {
					BackgroundColor = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.7,
					},
					ContentColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0,
					},
					BorderRadius = 9999,
				},
				Icon = {
					Size = 36 * x,
				},
				Track = {
					Opacity = 0,
					Spacing = {
						Top = 4 * x,
						Bottom = 4 * x,
					},
				},
			},
			Compact = {
				Handle = {
					Width = 2 * x,
				},
				Track = {
					Width = 12 * x,
				},
			},
			Wide = {
				Handle = {
					Width = 8 * x,
				},
				Track = {
					Width = 16 * x,
				},
			},
			Gamepad = {
				Handle = {
					Width = 16 * x,
				},
				Track = {
					Width = 16 * x,
				},
			},
		},
		TextField = {
			Base = {
				Field = {
					BorderColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0.8,
					},
					BorderRadius = 8 * x,
					Typography = {
						Font = Enum.Font.BuilderSans,
						FontSize = 20.16 * x,
						LineHeight = 1.111,
						LetterSpacing = 0,
					},
					Spacing = {
						Leading = 12 * x,
						Trailing = 12 * x,
					},
					Gap = 8 * x,
					Opacity = 1,
				},
				PlaceholderText = {
					ContentColor = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.4,
					},
				},
				FieldValue = {
					ContentColor = {
						Color3 = Color3.new(0.22353, 0.23137, 0.23922),
						Transparency = 0,
					},
				},
				IconLeading = {
					ContentColor = {
						Color3 = Color3.new(0, 0, 0),
						Transparency = 0.4,
					},
					Size = 16 * x,
				},
			},
			Error = {
				Field = {
					BorderColor = {
						Color3 = Color3.new(0.96863, 0.29412, 0.32157),
						Transparency = 0,
					},
				},
			},
			Disabled = {
				Field = { Opacity = 0.32 },
			},
		},

		InputLabel = {
			Base = {
				Typography = {
					Font = Enum.Font.BuilderSans,
					FontSize = 15.12 * x,
					LineHeight = 1.032,
					LetterSpacing = 0,
				},
				ContentColor = {
					Color3 = Color3.new(0.37647, 0.38039, 0.38431),
					Transparency = 0,
				},
				Spacing = {
					Bottom = 4 * x,
				},
				Opacity = 1,
			},
			Disabled = { Opacity = 0.32 },
		},

		HelperText = {
			Base = {
				Typography = {
					Font = Enum.Font.BuilderSansMedium,
					FontSize = 12.6 * x,
					LineHeight = 1.111,
					LetterSpacing = 0.01,
				},
				ContentColor = {
					Color3 = Color3.new(0.37647, 0.38039, 0.38431),
					Transparency = 0,
				},
				Padding = {
					Top = 4 * x,
				},
				Opacity = 1,
			},
			Error = {
				ContentColor = {
					Color3 = Color3.new(0.96863, 0.29412, 0.32157),
					Transparency = 0,
				},
			},
		},
	}
end