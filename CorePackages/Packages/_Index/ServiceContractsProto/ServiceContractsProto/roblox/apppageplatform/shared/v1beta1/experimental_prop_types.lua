local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local prop_types = require(script.Parent.prop_types)
local prop_types_engine = require(script.Parent.prop_types_engine)

local ExperimentalProp = {}
ExperimentalProp.__index = ExperimentalProp

function ExperimentalProp.new(p)
	return setmetatable({
		prop_builder = if p == nil or p.prop_builder == nil then nil else p.prop_builder,
		oneof_prop = if p == nil or p.oneof_prop == nil then nil else p.oneof_prop,
	}, ExperimentalProp)
end

function ExperimentalProp:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.prop_builder ~= nil then
		source, v = proto.writeTag(source, v, 1000, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.prop_builder)
	end

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "string_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "int32_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "int64_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "float_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "double_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "bool_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 6, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "struct_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 7, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "array_of_struct_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 8, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "string_array_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 9, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "image_string_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 10, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "image_set_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 11, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "icon_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 12, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "icon_size_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 13, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "foundation_icon_config_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 14, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "color_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 15, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "color_style_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 16, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "gradient_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 17, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "typography_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 18, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "typography_font_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 19, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "udim_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 20, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "udim2_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 21, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "vector2_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 22, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "ui_scaled_float_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 23, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "ui_scaled_udim_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 24, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "ui_scaled_udim2_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 25, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "fill_behavior_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 26, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "input_size_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 27, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "automatic_size_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 28, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "text_truncate_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 29, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "text_x_alignment_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 30, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "text_y_alignment_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 31, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "ui_flex_mode_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 32, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "scale_type_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 33, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "resampler_mode_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 34, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "size_constraint_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 35, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "selection_behavior_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 36, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "key_code_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v = proto.writeTag(source, v, 37, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function ExperimentalProp.decode(buf: buffer)
	local experimentalProp = ExperimentalProp.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			local _, v3 = proto.readVarInt(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "string_prop",
					value = prop_types.StringProp.decode(buf2),
				}
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "int32_prop",
					value = prop_types.Int32Prop.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "int64_prop",
					value = prop_types.Int64Prop.decode(buf2),
				}
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "float_prop",
					value = prop_types.FloatProp.decode(buf2),
				}
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "double_prop",
					value = prop_types.DoubleProp.decode(buf2),
				}
			elseif tag == 6 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "bool_prop",
					value = prop_types.BoolProp.decode(buf2),
				}
			elseif tag == 7 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "struct_prop",
					value = prop_types.StructProp.decode(buf2),
				}
			elseif tag == 8 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "array_of_struct_prop",
					value = prop_types.ArrayOfStructProp.decode(buf2),
				}
			elseif tag == 9 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "string_array_prop",
					value = prop_types.StringArrayProp.decode(buf2),
				}
			elseif tag == 10 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "image_string_prop",
					value = prop_types.ImageStringProp.decode(buf2),
				}
			elseif tag == 11 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "image_set_prop",
					value = prop_types.ImageSetProp.decode(buf2),
				}
			elseif tag == 12 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "icon_prop",
					value = prop_types.IconProp.decode(buf2),
				}
			elseif tag == 13 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "icon_size_prop",
					value = prop_types.IconSizeProp.decode(buf2),
				}
			elseif tag == 14 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "foundation_icon_config_prop",
					value = prop_types.FoundationIconConfigProp.decode(buf2),
				}
			elseif tag == 15 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "color_prop",
					value = prop_types.ColorProp.decode(buf2),
				}
			elseif tag == 16 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "color_style_prop",
					value = prop_types.ColorStyleProp.decode(buf2),
				}
			elseif tag == 17 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "gradient_prop",
					value = prop_types.GradientProp.decode(buf2),
				}
			elseif tag == 18 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "typography_prop",
					value = prop_types.TypographyProp.decode(buf2),
				}
			elseif tag == 19 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "typography_font_prop",
					value = prop_types.TypographyFontProp.decode(buf2),
				}
			elseif tag == 20 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "udim_prop",
					value = prop_types.UDimProp.decode(buf2),
				}
			elseif tag == 21 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "udim2_prop",
					value = prop_types.UDim2Prop.decode(buf2),
				}
			elseif tag == 22 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "vector2_prop",
					value = prop_types.Vector2Prop.decode(buf2),
				}
			elseif tag == 23 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "ui_scaled_float_prop",
					value = prop_types.UiScaledFloatProp.decode(buf2),
				}
			elseif tag == 24 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "ui_scaled_udim_prop",
					value = prop_types.UiScaledUDimProp.decode(buf2),
				}
			elseif tag == 25 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "ui_scaled_udim2_prop",
					value = prop_types.UiScaledUDim2Prop.decode(buf2),
				}
			elseif tag == 26 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "fill_behavior_prop",
					value = prop_types.FillBehaviorProp.decode(buf2),
				}
			elseif tag == 27 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "input_size_prop",
					value = prop_types.InputSizeProp.decode(buf2),
				}
			elseif tag == 28 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "automatic_size_prop",
					value = prop_types_engine.AutomaticSizeProp.decode(buf2),
				}
			elseif tag == 29 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "text_truncate_prop",
					value = prop_types_engine.TextTruncateProp.decode(buf2),
				}
			elseif tag == 30 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "text_x_alignment_prop",
					value = prop_types_engine.TextXAlignmentProp.decode(buf2),
				}
			elseif tag == 31 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "text_y_alignment_prop",
					value = prop_types_engine.TextYAlignmentProp.decode(buf2),
				}
			elseif tag == 32 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "ui_flex_mode_prop",
					value = prop_types_engine.UIFlexModeProp.decode(buf2),
				}
			elseif tag == 33 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "scale_type_prop",
					value = prop_types_engine.ScaleTypeProp.decode(buf2),
				}
			elseif tag == 34 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "resampler_mode_prop",
					value = prop_types_engine.ResamplerModeProp.decode(buf2),
				}
			elseif tag == 35 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "size_constraint_prop",
					value = prop_types_engine.SizeConstraintProp.decode(buf2),
				}
			elseif tag == 36 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "selection_behavior_prop",
					value = prop_types_engine.SelectionBehaviorProp.decode(buf2),
				}
			elseif tag == 37 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.oneof_prop = {
					type = "key_code_prop",
					value = prop_types_engine.KeyCodeProp.decode(buf2),
				}
			elseif tag == 1000 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				experimentalProp.prop_builder = buffer.tostring(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
		elseif v2 == proto.wireTypes.i32 then
			local _, v3 = proto.readFixed32(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.i64 then
			local _, v3 = proto.readFixed64(buf, v)
			v = v3
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return experimentalProp
end

function ExperimentalProp:jsonEncode()
	local v = {}

	if self.prop_builder ~= nil then
		v.propBuilder = self.prop_builder
	end

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "string_prop" then
			v.stringProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "int32_prop" then
			v.int32Prop = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "int64_prop" then
			v.int64Prop = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "float_prop" then
			v.floatProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "double_prop" then
			v.doubleProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "bool_prop" then
			v.boolProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "struct_prop" then
			v.structProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "array_of_struct_prop" then
			v.arrayOfStructProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "string_array_prop" then
			v.stringArrayProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "image_string_prop" then
			v.imageStringProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "image_set_prop" then
			v.imageSetProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "icon_prop" then
			v.iconProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "icon_size_prop" then
			v.iconSizeProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "foundation_icon_config_prop" then
			v.foundationIconConfigProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "color_prop" then
			v.colorProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "color_style_prop" then
			v.colorStyleProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "gradient_prop" then
			v.gradientProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "typography_prop" then
			v.typographyProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "typography_font_prop" then
			v.typographyFontProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "udim_prop" then
			v.udimProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "udim2_prop" then
			v.udim2Prop = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "vector2_prop" then
			v.vector2Prop = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "ui_scaled_float_prop" then
			v.uiScaledFloatProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "ui_scaled_udim_prop" then
			v.uiScaledUdimProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "ui_scaled_udim2_prop" then
			v.uiScaledUdim2Prop = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "fill_behavior_prop" then
			v.fillBehaviorProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "input_size_prop" then
			v.inputSizeProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "automatic_size_prop" then
			v.automaticSizeProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "text_truncate_prop" then
			v.textTruncateProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "text_x_alignment_prop" then
			v.textXAlignmentProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "text_y_alignment_prop" then
			v.textYAlignmentProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "ui_flex_mode_prop" then
			v.uiFlexModeProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "scale_type_prop" then
			v.scaleTypeProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "resampler_mode_prop" then
			v.resamplerModeProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "size_constraint_prop" then
			v.sizeConstraintProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "selection_behavior_prop" then
			v.selectionBehaviorProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "key_code_prop" then
			v.keyCodeProp = self.oneof_prop.value:jsonEncode()
		end
	end

	return v
end

function ExperimentalProp:jsonDecode()
	local experimentalProp = ExperimentalProp.new()

	if self.prop_builder ~= nil then
		experimentalProp.prop_builder = self.prop_builder
	end

	if self.propBuilder ~= nil then
		experimentalProp.prop_builder = self.propBuilder
	end

	if self.string_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "string_prop",
			value = prop_types.StringProp.jsonDecode(self.string_prop),
		}
	end

	if self.stringProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "string_prop",
			value = prop_types.StringProp.jsonDecode(self.stringProp),
		}
	end

	if self.int32_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "int32_prop",
			value = prop_types.Int32Prop.jsonDecode(self.int32_prop),
		}
	end

	if self.int32Prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "int32_prop",
			value = prop_types.Int32Prop.jsonDecode(self.int32Prop),
		}
	end

	if self.int64_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "int64_prop",
			value = prop_types.Int64Prop.jsonDecode(self.int64_prop),
		}
	end

	if self.int64Prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "int64_prop",
			value = prop_types.Int64Prop.jsonDecode(self.int64Prop),
		}
	end

	if self.float_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "float_prop",
			value = prop_types.FloatProp.jsonDecode(self.float_prop),
		}
	end

	if self.floatProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "float_prop",
			value = prop_types.FloatProp.jsonDecode(self.floatProp),
		}
	end

	if self.double_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "double_prop",
			value = prop_types.DoubleProp.jsonDecode(self.double_prop),
		}
	end

	if self.doubleProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "double_prop",
			value = prop_types.DoubleProp.jsonDecode(self.doubleProp),
		}
	end

	if self.bool_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "bool_prop",
			value = prop_types.BoolProp.jsonDecode(self.bool_prop),
		}
	end

	if self.boolProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "bool_prop",
			value = prop_types.BoolProp.jsonDecode(self.boolProp),
		}
	end

	if self.struct_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "struct_prop",
			value = prop_types.StructProp.jsonDecode(self.struct_prop),
		}
	end

	if self.structProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "struct_prop",
			value = prop_types.StructProp.jsonDecode(self.structProp),
		}
	end

	if self.array_of_struct_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "array_of_struct_prop",
			value = prop_types.ArrayOfStructProp.jsonDecode(self.array_of_struct_prop),
		}
	end

	if self.arrayOfStructProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "array_of_struct_prop",
			value = prop_types.ArrayOfStructProp.jsonDecode(self.arrayOfStructProp),
		}
	end

	if self.string_array_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "string_array_prop",
			value = prop_types.StringArrayProp.jsonDecode(self.string_array_prop),
		}
	end

	if self.stringArrayProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "string_array_prop",
			value = prop_types.StringArrayProp.jsonDecode(self.stringArrayProp),
		}
	end

	if self.image_string_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "image_string_prop",
			value = prop_types.ImageStringProp.jsonDecode(self.image_string_prop),
		}
	end

	if self.imageStringProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "image_string_prop",
			value = prop_types.ImageStringProp.jsonDecode(self.imageStringProp),
		}
	end

	if self.image_set_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "image_set_prop",
			value = prop_types.ImageSetProp.jsonDecode(self.image_set_prop),
		}
	end

	if self.imageSetProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "image_set_prop",
			value = prop_types.ImageSetProp.jsonDecode(self.imageSetProp),
		}
	end

	if self.icon_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "icon_prop",
			value = prop_types.IconProp.jsonDecode(self.icon_prop),
		}
	end

	if self.iconProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "icon_prop",
			value = prop_types.IconProp.jsonDecode(self.iconProp),
		}
	end

	if self.icon_size_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "icon_size_prop",
			value = prop_types.IconSizeProp.jsonDecode(self.icon_size_prop),
		}
	end

	if self.iconSizeProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "icon_size_prop",
			value = prop_types.IconSizeProp.jsonDecode(self.iconSizeProp),
		}
	end

	if self.foundation_icon_config_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "foundation_icon_config_prop",
			value = prop_types.FoundationIconConfigProp.jsonDecode(self.foundation_icon_config_prop),
		}
	end

	if self.foundationIconConfigProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "foundation_icon_config_prop",
			value = prop_types.FoundationIconConfigProp.jsonDecode(self.foundationIconConfigProp),
		}
	end

	if self.color_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "color_prop",
			value = prop_types.ColorProp.jsonDecode(self.color_prop),
		}
	end

	if self.colorProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "color_prop",
			value = prop_types.ColorProp.jsonDecode(self.colorProp),
		}
	end

	if self.color_style_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "color_style_prop",
			value = prop_types.ColorStyleProp.jsonDecode(self.color_style_prop),
		}
	end

	if self.colorStyleProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "color_style_prop",
			value = prop_types.ColorStyleProp.jsonDecode(self.colorStyleProp),
		}
	end

	if self.gradient_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "gradient_prop",
			value = prop_types.GradientProp.jsonDecode(self.gradient_prop),
		}
	end

	if self.gradientProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "gradient_prop",
			value = prop_types.GradientProp.jsonDecode(self.gradientProp),
		}
	end

	if self.typography_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "typography_prop",
			value = prop_types.TypographyProp.jsonDecode(self.typography_prop),
		}
	end

	if self.typographyProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "typography_prop",
			value = prop_types.TypographyProp.jsonDecode(self.typographyProp),
		}
	end

	if self.typography_font_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "typography_font_prop",
			value = prop_types.TypographyFontProp.jsonDecode(self.typography_font_prop),
		}
	end

	if self.typographyFontProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "typography_font_prop",
			value = prop_types.TypographyFontProp.jsonDecode(self.typographyFontProp),
		}
	end

	if self.udim_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "udim_prop",
			value = prop_types.UDimProp.jsonDecode(self.udim_prop),
		}
	end

	if self.udimProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "udim_prop",
			value = prop_types.UDimProp.jsonDecode(self.udimProp),
		}
	end

	if self.udim2_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "udim2_prop",
			value = prop_types.UDim2Prop.jsonDecode(self.udim2_prop),
		}
	end

	if self.udim2Prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "udim2_prop",
			value = prop_types.UDim2Prop.jsonDecode(self.udim2Prop),
		}
	end

	if self.vector2_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "vector2_prop",
			value = prop_types.Vector2Prop.jsonDecode(self.vector2_prop),
		}
	end

	if self.vector2Prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "vector2_prop",
			value = prop_types.Vector2Prop.jsonDecode(self.vector2Prop),
		}
	end

	if self.ui_scaled_float_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_scaled_float_prop",
			value = prop_types.UiScaledFloatProp.jsonDecode(self.ui_scaled_float_prop),
		}
	end

	if self.uiScaledFloatProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_scaled_float_prop",
			value = prop_types.UiScaledFloatProp.jsonDecode(self.uiScaledFloatProp),
		}
	end

	if self.ui_scaled_udim_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_scaled_udim_prop",
			value = prop_types.UiScaledUDimProp.jsonDecode(self.ui_scaled_udim_prop),
		}
	end

	if self.uiScaledUdimProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_scaled_udim_prop",
			value = prop_types.UiScaledUDimProp.jsonDecode(self.uiScaledUdimProp),
		}
	end

	if self.ui_scaled_udim2_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_scaled_udim2_prop",
			value = prop_types.UiScaledUDim2Prop.jsonDecode(self.ui_scaled_udim2_prop),
		}
	end

	if self.uiScaledUdim2Prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_scaled_udim2_prop",
			value = prop_types.UiScaledUDim2Prop.jsonDecode(self.uiScaledUdim2Prop),
		}
	end

	if self.fill_behavior_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "fill_behavior_prop",
			value = prop_types.FillBehaviorProp.jsonDecode(self.fill_behavior_prop),
		}
	end

	if self.fillBehaviorProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "fill_behavior_prop",
			value = prop_types.FillBehaviorProp.jsonDecode(self.fillBehaviorProp),
		}
	end

	if self.input_size_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "input_size_prop",
			value = prop_types.InputSizeProp.jsonDecode(self.input_size_prop),
		}
	end

	if self.inputSizeProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "input_size_prop",
			value = prop_types.InputSizeProp.jsonDecode(self.inputSizeProp),
		}
	end

	if self.automatic_size_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "automatic_size_prop",
			value = prop_types_engine.AutomaticSizeProp.jsonDecode(self.automatic_size_prop),
		}
	end

	if self.automaticSizeProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "automatic_size_prop",
			value = prop_types_engine.AutomaticSizeProp.jsonDecode(self.automaticSizeProp),
		}
	end

	if self.text_truncate_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "text_truncate_prop",
			value = prop_types_engine.TextTruncateProp.jsonDecode(self.text_truncate_prop),
		}
	end

	if self.textTruncateProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "text_truncate_prop",
			value = prop_types_engine.TextTruncateProp.jsonDecode(self.textTruncateProp),
		}
	end

	if self.text_x_alignment_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "text_x_alignment_prop",
			value = prop_types_engine.TextXAlignmentProp.jsonDecode(self.text_x_alignment_prop),
		}
	end

	if self.textXAlignmentProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "text_x_alignment_prop",
			value = prop_types_engine.TextXAlignmentProp.jsonDecode(self.textXAlignmentProp),
		}
	end

	if self.text_y_alignment_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "text_y_alignment_prop",
			value = prop_types_engine.TextYAlignmentProp.jsonDecode(self.text_y_alignment_prop),
		}
	end

	if self.textYAlignmentProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "text_y_alignment_prop",
			value = prop_types_engine.TextYAlignmentProp.jsonDecode(self.textYAlignmentProp),
		}
	end

	if self.ui_flex_mode_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_flex_mode_prop",
			value = prop_types_engine.UIFlexModeProp.jsonDecode(self.ui_flex_mode_prop),
		}
	end

	if self.uiFlexModeProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "ui_flex_mode_prop",
			value = prop_types_engine.UIFlexModeProp.jsonDecode(self.uiFlexModeProp),
		}
	end

	if self.scale_type_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "scale_type_prop",
			value = prop_types_engine.ScaleTypeProp.jsonDecode(self.scale_type_prop),
		}
	end

	if self.scaleTypeProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "scale_type_prop",
			value = prop_types_engine.ScaleTypeProp.jsonDecode(self.scaleTypeProp),
		}
	end

	if self.resampler_mode_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "resampler_mode_prop",
			value = prop_types_engine.ResamplerModeProp.jsonDecode(self.resampler_mode_prop),
		}
	end

	if self.resamplerModeProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "resampler_mode_prop",
			value = prop_types_engine.ResamplerModeProp.jsonDecode(self.resamplerModeProp),
		}
	end

	if self.size_constraint_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "size_constraint_prop",
			value = prop_types_engine.SizeConstraintProp.jsonDecode(self.size_constraint_prop),
		}
	end

	if self.sizeConstraintProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "size_constraint_prop",
			value = prop_types_engine.SizeConstraintProp.jsonDecode(self.sizeConstraintProp),
		}
	end

	if self.selection_behavior_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "selection_behavior_prop",
			value = prop_types_engine.SelectionBehaviorProp.jsonDecode(self.selection_behavior_prop),
		}
	end

	if self.selectionBehaviorProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "selection_behavior_prop",
			value = prop_types_engine.SelectionBehaviorProp.jsonDecode(self.selectionBehaviorProp),
		}
	end

	if self.key_code_prop ~= nil then
		experimentalProp.oneof_prop = {
			type = "key_code_prop",
			value = prop_types_engine.KeyCodeProp.jsonDecode(self.key_code_prop),
		}
	end

	if self.keyCodeProp ~= nil then
		experimentalProp.oneof_prop = {
			type = "key_code_prop",
			value = prop_types_engine.KeyCodeProp.jsonDecode(self.keyCodeProp),
		}
	end

	return experimentalProp
end

ExperimentalProp.descriptor = {
	name = "ExperimentalProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ExperimentalProp",
}

v.ExperimentalProp = ExperimentalProp

typeRegistry.default:register(v.ExperimentalProp)

return { ExperimentalProp = v.ExperimentalProp }