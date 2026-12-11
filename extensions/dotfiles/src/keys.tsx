// Hyprland Keys (Super+/): every key bound with a description, read live from
// `hyprctl binds -j`, so the list is always what Hyprland has right now.
// The descriptions are written in ~/.config/hypr/binds.lua.
import { Action, ActionPanel, List } from "@vicinae/api";
import { execFileSync } from "node:child_process";

type Bind = { modmask: number; key: string; keycode: number; description: string };

// modmask is a sum of bits, one per modifier.
const modifiers: [number, string][] = [[64, "Super"], [8, "Alt"], [4, "Ctrl"], [1, "Shift"]];

function keys(bind: Bind) {
	const held = modifiers.filter(([bit]) => bind.modmask & bit).map(([, name]) => name);
	// Workspace keys are bound by code: code:10 is the key 1, code:19 the key 0.
	const key = bind.key || String((bind.keycode - 9) % 10);
	return [...held, key].join(" + ");
}

export default function Keys() {
	let binds: Bind[];
	try {
		binds = JSON.parse(execFileSync("hyprctl", ["binds", "-j"], { encoding: "utf8" }));
	} catch {
		return (
			<List>
				<List.EmptyView title="Hyprland is not running" description="The keys come from `hyprctl binds`." />
			</List>
		);
	}
	return (
		<List searchBarPlaceholder="Search the keys...">
			{binds
				.filter((bind) => bind.description)
				.map((bind) => (
					<List.Item
						key={`${bind.modmask}-${bind.key}-${bind.keycode}`}
						title={bind.description}
						accessories={[{ text: keys(bind) }]}
						keywords={keys(bind).toLowerCase().split(" + ")}
						actions={
							<ActionPanel>
								<Action.CopyToClipboard title="Copy the Keys" content={keys(bind)} />
							</ActionPanel>
						}
					/>
				))}
		</List>
	);
}
