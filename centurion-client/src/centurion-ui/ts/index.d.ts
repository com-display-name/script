import { Response } from "@rbxts/centurion";

export interface Options {
	hide_on_lost_focus: boolean;
	activation_keys: Enum.KeyCode[];
	theme: Theme;
	font: Font;
	transparency: number;
	format_date: (log: Log) => string;
	visible_suggestions: number;
	max_suggestions: number;

	header_title: string;
	header_icon: string;
	clear_button: boolean;

	text_size: number;
	subtext_size: number;

	anchor: Vector2;
	width: UDim;
	position: UDim2;
	display_order: number;
}

export interface Theme {
	background: Color3;
	surface: Color3;
	text: Color3;
	subtext: Color3;
	highlight: Color3;
	success: Color3;
	error: Color3;
}

export interface Log {
	command: string;
	response: Response;
}

export namespace CenturionUI {
	export function Mount(keys?: Enum.KeyCode[]): void;

	export function Unmount(): void;

	export function Configure(options: Partial<Options>): void;

	export function Clear(): void;

	export function Notify(message: string, success?: boolean, command?: string): void;

	export function Open(): void;

	export function Close(): void;

	export function Toggle(): void;

	export function IsOpen(): boolean;

	export const Themes: {
		frappe: Theme;
		macchiato: Theme;
		latte: Theme;
		mocha: Theme;
		roblox: Theme;
	};
}
