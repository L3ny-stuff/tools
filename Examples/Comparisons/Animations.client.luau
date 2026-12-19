-- Interaction animations
-- Replay each motion from 0 through 6. Each row uses the same range so you can compare the easing.
-- Enable this sample alone in the examples folder, or use a LocalScript in StarterPlayerScripts.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	types = {Checkbox = 1, Switch = 1, Slider = 1, RangeSlider = 1, Button = 1, Input = 1, Progress = 1, Dropdown = 1, ColorPicker = 1, Segments = 1, IconStrip = 1, Curve = 1, ItemGrid = 1, BarChart = 1, BindTable = 1}, -- Full kit default. Omit this line in a focused build.
	name = "LenyExampleAnimations", title = "Interaction animations",
	animation = 1, settingsTab = false,
})
local Tab = Library:createTab({text = "Motion", icon = "grid"})
local Page = Tab:createSubTab({text = "Compare"})

-- Zero is Instant. Starting at one would skip the reduced-motion comparison.
-- These are control effects. Page transitions and window visibility have their own settings.
for number = 0, 6 do
	local id = "effect." .. number
	local card = Page:createSection({
		id = id, text = number .. "   " .. Leny.animations[number],
		position = number > 3 and "Right" or "Left",
	})
	local meter = card:createProgress({id = id .. ".meter", text = "Level", default = 80, animation = number})
	local mark = card:createToggle({id = id .. ".mark", text = "Enabled", state = true, animation = number})
	card:createButton({
		id = id .. ".replay", text = "Replay", animation = number,
		callback = function()
			-- Reset silently, then play one transition. Direct user input can interrupt it.
			meter:set(10, true)
			mark:set(false, true)
			meter:set(80)
			mark:set(true)
		end,
	})
end

-- Choose a motion in the page list to apply it to every enabled interactive design.
-- Directly open menus, focus fields and click buttons to test their native feedback.
local shortcut = Library:bindKey({id="demo.bind",text="Preview",default="V",group="Tools"})
Library:bindKey({id="demo.focus",text="Focus",default="B",group="View"})

-- Design and animation examples. Each page covers all interactive families.
-- Defer this large gallery until a motion is selected.
for _, Animation in ipairs({0, 1, 2, 3, 4, 5, 6}) do
	Tab:createSubTab({
		text = Animation .. "   " .. Leny.animations[Animation],
		build = function(Page)
			-- Checkbox designs
			do
				local CheckboxTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
				local Prefix = "motion." .. Animation .. ".Checkbox."
				local Section = Page:createSection({id = Prefix .. "card", text = "Checkbox", position = "Left"})
				local Controls = {}

				for Index, Type in ipairs(CheckboxTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Checkbox[Type])
					local Control = Section:createCheckbox({
						id = Id, text = Label, type = Type, animation = Animation,
						state = true,
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							Control:set(false, true)
							Control:set(true)
						end
					end,
				})
			end

			-- Switch designs
			do
				local SwitchTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22}
				local Prefix = "motion." .. Animation .. ".Switch."
				local Section = Page:createSection({id = Prefix .. "card", text = "Switch", position = "Right"})
				local Controls = {}

				for Index, Type in ipairs(SwitchTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Switch[Type])
					local Control = Section:createSwitch({
						id = Id, text = Label, type = Type, animation = Animation,
						state = Index % 2 == 1,
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							Control:set(not Control.value)
						end
					end,
				})
			end

			-- Slider designs
			do
				local SliderTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
				local Prefix = "motion." .. Animation .. ".Slider."
				local Section = Page:createSection({id = Prefix .. "card", text = "Slider", position = "Left"})
				local Controls = {}

				for Index, Type in ipairs(SliderTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Slider[Type])
					local Control = Section:createSlider({
						id = Id, text = Label, type = Type, animation = Animation,
						default = (Index * 7 + 13) % 101, suffix = "%",
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							Control:set(Control.value > 50 and 15 or 85)
						end
					end,
				})
			end

			-- RangeSlider designs
			do
				local RangeSliderTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
				local Prefix = "motion." .. Animation .. ".RangeSlider."
				local Section = Page:createSection({id = Prefix .. "card", text = "RangeSlider", position = "Right"})
				local Controls = {}

				for Index, Type in ipairs(RangeSliderTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.RangeSlider[Type])
					local Control = Section:createRangeSlider({
						id = Id, text = Label, type = Type, animation = Animation,
						default = {Index * 3, 96 - Index},
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							Control:set(Control.value[1] < 25 and {32, 68} or {6, 94})
						end
					end,
				})
			end

			-- Button designs
			do
				local ButtonTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
				local Prefix = "motion." .. Animation .. ".Button."
				local Section = Page:createSection({id = Prefix .. "card", text = "Button", position = "Left"})

				for Index, Type in ipairs(ButtonTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Button[Type])
					Section:createButton({
						id = Id, text = Label, type = Type, animation = Animation,
						callback = function()
							Library:notify({text = Label .. " pressed", duration = 1})
						end,
					})
				end
			end

			-- Input designs
			do
				local InputTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
				local Prefix = "motion." .. Animation .. ".Input."
				local Section = Page:createSection({id = Prefix .. "card", text = "Input", position = "Right"})

				for Index, Type in ipairs(InputTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Input[Type])
					Section:createInput({
						id = Id, text = Label, type = Type, animation = Animation,
						placeholder = "Click to focus",
					})
				end
			end

			-- Progress designs
			do
				local ProgressTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18}
				local Prefix = "motion." .. Animation .. ".Progress."
				local Section = Page:createSection({id = Prefix .. "card", text = "Progress", position = "Left"})
				local Controls = {}

				for Index, Type in ipairs(ProgressTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Progress[Type])
					Section:createLabel({id = Id .. ".label", text = Label})
					local Control = Section:createProgress({
						id = Id, text = Label, type = Type, animation = Animation,
						default = (Index * 6 + 24) % 101,
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							Control:set(Control.value > 50 and 12 or 90)
						end
					end,
				})
			end

			-- Dropdown designs
			do
				local DropdownTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24}
				local Prefix = "motion." .. Animation .. ".Dropdown."
				local Section = Page:createSection({id = Prefix .. "card", text = "Dropdown", position = "Right"})

				for Index, Type in ipairs(DropdownTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Dropdown[Type])
					Section:createDropdown({
						id = Id, text = Label, type = Type, animation = Animation,
						list = {"Studio", "Daylight", "Twilight", "Night"}, default = "Studio", search = true,
					})
				end
			end

			-- ColorPicker designs
			do
				local ColorPickerTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22}
				local Prefix = "motion." .. Animation .. ".ColorPicker."
				local Section = Page:createSection({id = Prefix .. "card", text = "ColorPicker", position = "Left"})
				local Colors = {"86ACFF", "80D8BF", "F4B86A", "F695B4", "AE98ED", "80C9ED"}

				for Index, Type in ipairs(ColorPickerTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.ColorPicker[Type])
					Section:createColorPicker({
						id = Id, text = Label, type = Type, animation = Animation,
						default = Color3.fromHex(Colors[(Type - 1) % #Colors + 1]),
					})
				end
			end

			-- Segments designs
			do
				local SegmentsTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
				local Prefix = "motion." .. Animation .. ".Segments."
				local Section = Page:createSection({id = Prefix .. "card", text = "Segments", position = "Right"})
				local Controls = {}

				for Index, Type in ipairs(SegmentsTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Segments[Type])
					local Control = Section:createSegments({
						id = Id, text = Label, type = Type, animation = Animation,
						items = {"Near", "Mid", "Far"},
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							local First, Second = Control.items[1].id, Control.items[2].id
							Control:set(Control.value == First and Second or First)
						end
					end,
				})
			end

			-- IconStrip designs
			do
				local IconStripTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
				local Prefix = "motion." .. Animation .. ".IconStrip."
				local Section = Page:createSection({id = Prefix .. "card", text = "IconStrip", position = "Left"})
				local Controls = {}

				for Index, Type in ipairs(IconStripTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.IconStrip[Type])
					local Control = Section:createIconStrip({
						id = Id, text = Label, type = Type, animation = Animation,
						items = {"grid", "eye", "sun", "camera"},
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							local First, Second = Control.items[1].id, Control.items[2].id
							Control:set(Control.value == First and Second or First)
						end
					end,
				})
			end

			-- Curve designs
			do
				local CurveTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
				local Prefix = "motion." .. Animation .. ".Curve."
				local Section = Page:createSection({id = Prefix .. "card", text = "Curve", position = "Right"})
				local Controls = {}

				for Index, Type in ipairs(CurveTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.Curve[Type])
					local Control = Section:createCurve({
						id = Id, text = Label, type = Type, animation = Animation,
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							Control:set(Control.value[1] > 0.5 and {0.1, 0.18, 0.24, 0.47, 0.67, 1} or {1, 0.7, 0.48, 0.15, 0.02, 0.08})
						end
					end,
				})
			end

			-- ItemGrid designs
			do
				local ItemGridTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
				local Prefix = "motion." .. Animation .. ".ItemGrid."
				local Section = Page:createSection({id = Prefix .. "card", text = "ItemGrid", position = "Left"})
				local Controls = {}

				for Index, Type in ipairs(ItemGridTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.ItemGrid[Type])
					local Control = Section:createItemGrid({
						id = Id, text = Label, type = Type, animation = Animation,
						items = {
							{id = "Mint", group = "Cool", color = Color3.fromHex("69D8B8")},
							{id = "Ice", group = "Cool", color = Color3.fromHex("80AFFF")},
							{id = "Rose", group = "Warm", color = Color3.fromHex("F18FA3")},
							{id = "Honey", group = "Warm", color = Color3.fromHex("F6C887")},
							"Slate", "Pearl", "Ocean",
						},
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							local First, Second = Control.items[1].id, Control.items[2].id
							Control:set(Control.value == First and Second or First)
						end
					end,
				})
			end

			-- BarChart designs
			do
				local BarChartTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
				local Prefix = "motion." .. Animation .. ".BarChart."
				local Section = Page:createSection({id = Prefix .. "card", text = "BarChart", position = "Right"})
				local Controls = {}

				for Index, Type in ipairs(BarChartTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.BarChart[Type])
					local Control = Section:createBarChart({
						id = Id, text = Label, type = Type, animation = Animation,
						items = {
							{id = "A", value = 31}, {id = "B", value = 62},
							{id = "C", value = 40}, {id = "D", value = 85},
						},
					})
					table.insert(Controls, Control)
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						for _, Control in ipairs(Controls) do
							Control:setValues(Control.items[1].value > 50 and {31, 62, 40, 85} or {83, 28, 65, 32})
						end
					end,
				})
			end

			-- BindTable designs
			do
				local BindTableTypes = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
				local Prefix = "motion." .. Animation .. ".BindTable."
				local Section = Page:createSection({id = Prefix .. "card", text = "BindTable", position = "Left"})

				for Index, Type in ipairs(BindTableTypes) do
					local Id = Prefix .. Type
					local Label = string.format("%02d   %s", Type, Leny.types.BindTable[Type])
					Section:createBindTable({
						id = Id, text = Label, type = Type, animation = Animation,
					})
				end
				Section:createButton({
					id = Prefix .. "replay", text = "Replay all", animation = 0,
					callback = function()
						shortcut:setMode(shortcut.mode == "Hold" and "Toggle" or "Hold")
					end,
				})
			end
		end,
	})
end

Library:createProfiles()
Library:mount()
