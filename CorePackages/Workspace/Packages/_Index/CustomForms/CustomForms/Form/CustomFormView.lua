local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local CustomFormResultBar = require(script.Parent.CustomFormResultBar)
local CustomFormSelection = require(script.Parent.CustomFormSelection)

local function text(text2: string?, layoutOrder: number, testId: string, flag: boolean?)
	if text2 and text2 ~= "" then
		return (React.createElement(Foundation.Text, {
			Text = text2,
			LayoutOrder = layoutOrder,
			testId = testId,
			tag = {
				["size-full-0 auto-y text-body-medium text-align-x-left"] = true,
				["content-alert"] = flag == true,
				["content-default"] = flag ~= true,
			},
		}))
	end
	return nil
end

local function renderOption(props, field, option, layoutOrder: number)
	if option.result then
		return React.createElement(CustomFormResultBar, {
			label = option.label,
			percentage = option.result.percentage,
			isSelected = option.isChosen,
			viewerUserId = props.viewerUserId,
			layoutOrder = layoutOrder,
			testId = `{option.testId}--result`,
		})
	end
	local hasRowWidth = field.rowWidth ~= nil
	return React.createElement(Foundation.View, {
		LayoutOrder = layoutOrder,
		Size = if field.rowWidth then UDim2.fromOffset(field.rowWidth, 0) else nil,
		onActivated = if props.isEditable then option.onActivated else nil,
		tag = {
			["row align-y-center auto-y padding-x-medium padding-y-medium"] = true,
			["size-full-0"] = not hasRowWidth,
			["stroke-standard radius-medium"] = true,
			["stroke-emphasis"] = option.isChosen,
			["stroke-default"] = not option.isChosen,
		},
		testId = option.testId,
	}, {
		Input = if field.fieldType == "Radio"
			then React.createElement(Foundation.RadioGroup.Item, {
				value = option.optionId,
				label = option.label,
				isDisabled = not props.isEditable,
				LayoutOrder = 1,
			})
			else React.createElement(Foundation.Checkbox, {
				label = option.label,
				isChecked = option.isChosen,
				isDisabled = not props.isEditable,
				onActivated = option.onActivated,
				Selectable = false,
				LayoutOrder = 1,
				testId = `{option.testId}--input`,
			}),
	})
end

local function renderField(props, field, layoutOrder: number)
	local optionsByOptionId = {}
	for k, option in field.options do
		optionsByOptionId[option.optionId] = renderOption(props, field, option, k)
	end
	local children = {}
	for k, err in field.errors do
		children[`Server{k}`] = text(err, k, `{field.testId}--error-{k}`, true)
	end
	children.Required = text(field.requiredMessage, 0, `{field.testId}--required`, true)
	return React.createElement(Foundation.View, {
		LayoutOrder = layoutOrder,
		tag = "col gap-small size-full-0 auto-y",
		testId = field.testId,
	}, {
		Label = text(field.label, 1, `{field.testId}--label`),
		Options = if field.fieldType == "Radio" and not field.showResults
			then React.createElement(Foundation.RadioGroup.Root, {
				value = field.selectedRadio,
				onValueChanged = field.onRadioChanged,
				Selectable = false,
				LayoutOrder = 2,

				testId = `{field.testId}--radio`,
			}, optionsByOptionId)
			else React.createElement(
				Foundation.View,
				{ LayoutOrder = 2, tag = "col gap-small size-full-0 auto-y" },
				optionsByOptionId
			),

		Errors = if next(children)
			then React.createElement(
				Foundation.View,
				{ LayoutOrder = 3, tag = "col gap-xsmall size-full-0 auto-y" },
				children
			)
			else nil,
	})
end

local function CustomFormView(props)
	local testId = props.testId
	local children = {}
	for layoutOrder, section in props.sections do
		local fieldsByFieldId = {}
		for k, field in section.fields do
			fieldsByFieldId[field.fieldId] = renderField(props, field, k)
		end
		children[section.id] = React.createElement(Foundation.View, {
			LayoutOrder = layoutOrder,
			tag = "col gap-large size-full-0 auto-y",
			testId = section.testId,
		}, {
			Header = text(section.header, 1, `{section.testId}--header`),
			Fields = React.createElement(
				Foundation.View,
				{ LayoutOrder = 2, tag = "col gap-large size-full-0 auto-y" },
				fieldsByFieldId
			),
		})
	end

	local children2 = {}
	for k, formError in props.formErrors do
		children2[tostring(k)] = text(formError, k, `{testId}--error-{k}`, true)
	end
	children2.Invalid = text(props.failureMessage, 0, `{testId}--error`, true)

	return React.createElement(Foundation.View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-large size-full-0 auto-y padding-large stroke-standard stroke-default radius-medium bg-surface-100",
		testId = testId,
	}, {
		Title = if props.title and props.title ~= ""
			then React.createElement(Foundation.Text, {
				Text = props.title,
				LayoutOrder = 1,
				testId = `{testId}--title`,
				tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
			})
			else nil,

		Description = text(props.description, 2, `{testId}--description`),
		Sections = React.createElement(Foundation.View, {
			LayoutOrder = 3,
			tag = "col gap-large size-full-0 auto-y",
			testId = `{testId}--sections`,
			onAbsoluteSizeChanged = props.onSectionsSizeChanged,
		}, children),
		Summary = if props.summary
			then React.createElement(Foundation.Text, {
				Text = props.summary,
				LayoutOrder = 4,
				testId = `{testId}--summary`,
				tag = "size-full-0 auto-y text-label-small text-align-x-right content-default",
			})
			else nil,

		DisabledMessage = text(props.disabledMessage, 4, `{testId}--disabled`),
		Errors = if next(children2)
			then React.createElement(
				Foundation.View,
				{ LayoutOrder = 5, tag = "col gap-small size-full-0 auto-y" },
				children2
			)
			else nil,

		Submit = if props.submitLabel and props.submitLabel ~= ""
			then React.createElement(Foundation.Button, {
				ref = props.submitRef,
				text = props.submitLabel,
				isDisabled = not props.isEditable,
				isLoading = props.isSubmitting,
				onActivated = props.onSubmit,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				LayoutOrder = 6,
				testId = `{testId}--submit`,
			})
			else nil,
	})
end

return CustomFormView