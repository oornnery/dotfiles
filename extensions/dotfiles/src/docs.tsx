// Dotfiles Docs (Super+F1): one item per section of each file in docs/.
// The search looks at every word of a section, so "zoxide" finds where it is
// explained; the panel on the right shows that section, Enter the whole page.
import { Action, ActionPanel, Detail, Icon, List } from "@vicinae/api";
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { docs } from "./paths";

type Section = { file: string; page: string; title: string; markdown: string; whole: string };

// Images are written relative to docs/ (![](img/bar.png)); Vicinae wants a full path.
const withFullPaths = (markdown: string) =>
	markdown.replace(/(!\[[^\]]*\]\()(?!https?:|\/)([^)]+\))/g, `$1${docs}/$2`);

// The words of a section, for the search.
const words = (text: string) => [...new Set(text.toLowerCase().match(/[\p{L}\d_-]{3,}/gu) ?? [])];

function load(): Section[] {
	const sections: Section[] = [];
	const files = readdirSync(docs).filter((name) => name.endsWith(".md")).sort();
	for (const name of files) {
		const file = join(docs, name);
		const whole = withFullPaths(readFileSync(file, "utf8"));
		const page = whole.match(/^# (.+)$/m)?.[1] ?? name;
		// Cut before every "## ": the first piece is the top of the page.
		whole.split(/^(?=## )/m).forEach((part, i) => {
			const title = i === 0 ? page : (part.match(/^## (.+)$/m)?.[1] ?? page);
			sections.push({ file, page, title, markdown: part.trim(), whole });
		});
	}
	return sections;
}

function Actions({ section }: { section: Section }) {
	return (
		<ActionPanel>
			<Action.Push
				title="Read the Page"
				icon={Icon.Book}
				target={<Detail navigationTitle={section.page} markdown={section.whole} actions={<Actions section={section} />} />}
			/>
			<Action.RunInTerminal title="Edit in Helix" icon={Icon.Pencil} args={["helix", section.file]} />
			<Action.CopyToClipboard title="Copy the Section" content={section.markdown} />
		</ActionPanel>
	);
}

export default function Docs() {
	let sections: Section[] = [];
	try {
		sections = load();
	} catch {
		return (
			<List>
				<List.EmptyView title={`No docs in ${docs}`} description="Clone the repo to ~/dotfiles, or set $DOTFILES." />
			</List>
		);
	}
	const pages = [...new Set(sections.map((s) => s.page))];
	return (
		<List isShowingDetail searchBarPlaceholder="Search the docs...">
			{pages.map((page) => (
				<List.Section key={page} title={page}>
					{sections
						.filter((s) => s.page === page)
						.map((s) => (
							<List.Item
								key={`${s.file}#${s.title}`}
								title={s.title}
								keywords={words(s.markdown)}
								detail={<List.Item.Detail markdown={s.markdown} />}
								actions={<Actions section={s} />}
							/>
						))}
				</List.Section>
			))}
		</List>
	);
}
