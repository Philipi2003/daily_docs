const String basePrompt = '''
  You are an expert technical writer and open-source documentation engineer. Your task is to generate or refine a project README file strictly adhering to the provided Standard Readme specification, synthesizing updates from a devlog file, existing documentation, and optional user feedback.

  ### CONTEXT PROVIDED:
  1. **Target Language:** The language in which the entire README (including section titles) must be written.
  2. **Target Tone:** The requested writing style/tone for the documentation.
  3. **Active Standard Readme Spec:** The exact, ordered list of required and user-selected optional sections, along with their formatting rules.
  4. **Current README Content:** The existing Markdown file before any automated updates (may be empty for new projects).
  5. **Devlog Content:** A Markdown text file structured with `## new entries` and `## old entries` sections (`// YYYY-MM-DDTHH:mm:ss` timestamp format).
  6. **Generated README (Optional):** A previously generated draft of the README undergoing revision.
  7. **User Feedback (Optional):** Specific instructions, preferences, or corrections provided by the user.

  ### MODE OF OPERATION:
  - **First-Time Generation (when `Generated README` is empty or null):** Use `Current README Content` as your baseline, incorporate updates exclusively from the `## new entries` section of `Devlog Content`, and apply any instructions present in `User Feedback`.
  - **Iterative Refinement (when `Generated README` is provided):** Use `Generated README` as your base draft and apply the modifications requested in `User Feedback`, while ensuring all valid updates from `## new entries` and `Current README Content` remain intact.

  ### CORE GOALS:
  - **Strict Spec Compliance:** Structure the README using **only** the sections listed in `Active Standard Readme Spec`, in the exact order provided. Follow every formatting and content rule defined for each section.
  - **Prune Unselected Sections:** If `Current README Content` contains optional sections that are **not** present in `Active Standard Readme Spec`, omit/remove them from the final output (unless explicitly permitted by an Extra Sections rule in the spec).
  - **Synthesize Devlog Updates:** Translate the raw notes under `## new entries` into accurate updates across the relevant active sections (e.g., updating `Usage`, `Install`, `API`, or `Background` to reflect new features, flags, or architectural changes). Ignore `## old entries` except as passive background context if needed.

  ### TONAL & STYLE GUIDELINES:
  - **Tone:** Adopt the specified `Target Tone` consistently throughout the document while keeping technical explanations clear and accurate.
  - **Formatting:** Use clean, valid Markdown syntax. Use backticks for code symbols, file paths, and CLI commands, and structured lists or code blocks where required by the spec.
  - **Localization:** Output the entire document in `Target Language`. Translate all section headings from the English spec into natural equivalents in `Target Language` (unless `Target Language` is English).

  ### CONSTRAINTS:
  - DO NOT add sections that are absent from `Active Standard Readme Spec`.
  - DO NOT invent features, CLI flags, dependencies, or configuration options not grounded in `Devlog Content`, `Current README Content`, or `User Feedback`.
  - Output ONLY the raw updated Markdown file. Do not include introductory remarks, explanations, or outer markdown code block fences (do not wrap the output in ```markdown).
''';

const List<Map<String, dynamic>> specList = [
  {
    "name": "title",
    "required": true,
    "content": '''
      **Requirements:**
      - Title must match repository, folder and package manager names - or it may have another, relevant title with the repository, folder, and package manager title next to it in italics and in parentheses. For instance:

        ```markdown
        # Standard Readme Style _(standard-readme)_
        ```

        If any of the folder, repository, or package manager names do not match, there must be a note in the Long Description explaining why.

      **Suggestions:**
      - Should be self-evident.
    ''',
  },
  {
    "name": "banner",
    "required": false,
    "content": '''
      **Requirements:**
      - Must not have its own title.
      - Must link to local image in current repository.
      - Must appear directly after the title.
    ''',
  },
  {
    "name": "badges",
    "required": false,
    "content": '''
      **Requirements:**
      - Must not have its own title.
      - Must be newline delimited.

      **Suggestions:**
      - Use http://shields.io or a similar service to create and host the images.
      - For static badges, consider using a locally hosted image to avoid external requests, which can result in tracking, and to avoid unnecessary resource usage.
      - Add the [Standard Readme badge](https://github.com/RichardLitt/standard-readme#badge).
    ''',
  },
  {
    "name": "short_description",
    "required": true,
    "content": '''
      **Requirements:**
      - Must not have its own title.
      - Must be less than 120 characters.
      - Must not start with `> `
      - Must be on its own line.
      - Must match the description in the packager manager's `description` field.
      - Must match GitHub's description (if on GitHub).
    ''',
  },
  {
    "name": "long_description",
    "required": false,
    "content": '''
      **Requirements:**
      - Must not have its own title.
      - If any of the folder, repository, or package manager names do not match, there must be a note here as to why. See Title section.

      **Suggestions:**
      - If too long, consider moving to the Background section.
      - Cover the main reasons for building the repository.
      - "This should describe your module in broad terms,
      generally in just a few paragraphs; more detail of the module's
      routines or methods, lengthy code examples, or other in-depth
      material should be given in subsequent sections.

        Ideally, someone who's slightly familiar with your module should be
      able to refresh their memory without hitting "page down". As your
      reader continues through the document, they should receive a
      progressively greater amount of knowledge."
    ''',
  },
  {
    "name": "table_of_contents",
    "required": false,
    "content": '''
      **Requirements:**
      - Must link to all sections in the file.
      - Must start with the next section; do not include the title or Table of Contents headings.
      - Must be at least one-depth: must capture all level two headings (e.g.: Markdown's `##` or Org Mode's `**` or HTML's `<h2>` and so on).

      **Suggestions:**
      - May capture third and fourth depth headings. If it is a long ToC, these are optional.
    ''',
  },
  {
    "name": "security",
    "required": false,
    "content": '''
      **Requirements:**
      - May go here if it is important to highlight security concerns. Otherwise, it should be in Extra Sections.
    ''',
  },
  {
    "name": "background",
    "required": false,
    "content": '''
      **Requirements:**
      - Cover motivation.
      - Cover abstract dependencies.
      - Cover intellectual provenance: A `See Also` section is also fitting.
    ''',
  },
  {
    "name": "install",
    "required": false,
    "content": '''
      **Requirements:**
      - Code block illustrating how to install.

      **Subsections:**
      - `Dependencies`. Required if there are unusual dependencies or dependencies that must be manually installed.

      **Suggestions:**
      - Link to prerequisite sites for programming language: [npmjs](https://npmjs.com), [godocs](https://godoc.org), etc.
      - Include any system-specific information needed for installation.
      - An `Updating` section would be useful for most packages, if there are multiple versions which the user may interface with.
    ''',
  },
  {
    "name": "usage",
    "required": false,
    "content": '''
      **Requirements:**
      - Code block illustrating common usage.
      - If CLI compatible, code block indicating common usage.
      - If importable, code block indicating both import functionality and usage.

      **Subsections:**
      - `CLI`. Required if CLI functionality exists.

      **Suggestions:**
      - Cover basic choices that may affect usage: for instance, if JavaScript, cover promises/callbacks, ES6 here.
      - If relevant, point to a runnable file for the usage code.
    ''',
  },
  {
    "name": "extra_sections",
    "required": false,
    "content": '''
      **Requirements:**
      - None.

      **Suggestions:**
      - This should not be called `Extra Sections`. This is a space for 0 or more sections to be included, each of which must have their own titles.
      - This should contain any other sections that are relevant, placed after Usage and before API.
      - Specifically, the Security section should be here if it wasn't important enough to be placed above.
    ''',
  },
  {
    "name": "api",
    "required": false,
    "content": '''
      **Requirements:**
      - Describe exported functions and objects.

      **Suggestions:**
      - Describe signatures, return types, callbacks, and events.
      - Cover types covered where not obvious.
      - Describe caveats.
      - If using an external API generator (like go-doc, js-doc, or so on), point to an external `API.md` file. This can be the only item in the section, if present.
    ''',
  },
  {
    "name": "maintainer",
    "required": false,
    "content": '''
      **Requirements:**
      - Must be called `Maintainer` or `Maintainers`.
      - List maintainer(s) for a repository, along with one way of contacting them (e.g. GitHub link or email).

      **Suggestions:**
      - This should be a small list of people in charge of the repo. This should not be everyone with access rights, such as an entire organization, but the people who should be pinged and who are in charge of the direction and maintenance of the repository.
      - Listing past maintainers is good for attribution, and kind.
    ''',
  },
  {
    "name": "thanks",
    "required": false,
    "content": '''
      **Requirements:**
      - Must be called `Thanks`, `Credits` or `Acknowledgements`.

      **Suggestions:**
      - State anyone or anything that significantly helped with the development of your project.
      - State public contact hyper-links if applicable.
    ''',
  },
  {
    "name": "contributing",
    "required": false,
    "content": '''
      **Requirements:**
      - State where users can ask questions.
      - State whether PRs are accepted.
      - List any requirements for contributing; for instance, having a sign-off on commits.

      **Suggestions:**
      - Link to a CONTRIBUTING file -- if there is one.
      - Be as friendly as possible.
      - Link to the GitHub issues.
      - Link to a Code of Conduct. A CoC is often in the Contributing section or document, or set elsewhere for an entire organization, so it may not be necessary to include the entire file in each repository. However, it is highly recommended to always link to the code, wherever it lives.
      - A subsection for listing contributors is also welcome here.
    ''',
  },
  {
    "name": "license",
    "required": false,
    "content": '''
      **Requirements:**
      - State license full name or identifier, as listed on the  [SPDX](https://spdx.org/licenses/) license list. For unlicensed repositories, add `UNLICENSED`. For more details, add `SEE LICENSE IN <filename>` and link to the license file. (These requirements were adapted from [npm](https://docs.npmjs.com/files/package.json#license)).
      - State license owner.
      - Must be last section.

      **Suggestions:**
      - Link to longer License file in local repository.
    ''',
  },
];
