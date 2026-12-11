// Snippets (Super+Shift+/): the pet snippets, grouped by their first tag.
// Enter copies the command, Ctrl+Enter pastes it in the window you came from.
// <name=default> in a command is a parameter: pet asks for it, here you edit it.
import { Action, ActionPanel, List } from "@vicinae/api";
import { readFileSync } from "node:fs";
import { parse } from "smol-toml";
import { snippets as file } from "./paths";

type Snippet = { description: string; command: string; tag?: string[] };

export default function Snippets() {
	let snippets: Snippet[];
	try {
		snippets = (parse(readFileSync(file, "utf8")) as { snippets?: Snippet[] }).snippets ?? [];
	} catch {
		return (
			<List>
				<List.EmptyView title={`Cannot read ${file}`} />
			</List>
		);
	}
	const groups = [...new Set(snippets.map((s) => s.tag?.[0] ?? "other"))];
	return (
		<List isShowingDetail searchBarPlaceholder="Search the snippets...">
			{groups.map((group) => (
				<List.Section key={group} title={group}>
					{snippets
						.filter((s) => (s.tag?.[0] ?? "other") === group)
						.map((s) => (
							<List.Item
								key={s.description}
								title={s.description}
								keywords={[...(s.tag ?? []), ...s.command.split(/\s+/)]}
								detail={<List.Item.Detail markdown={"```sh\n" + s.command.trim() + "\n```"} />}
								actions={
									<ActionPanel>
										<Action.CopyToClipboard title="Copy the Command" content={s.command.trim()} />
										<Action.Paste title="Paste in the Window" content={s.command.trim()} />
										<Action.RunInTerminal title="Edit the Snippets" args={["helix", file]} />
									</ActionPanel>
								}
							/>
						))}
				</List.Section>
			))}
		</List>
	);
}
