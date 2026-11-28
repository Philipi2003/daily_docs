# daily_docs

<!-- DAILYDOCS:LANG_SWITCHER_START -->
[![en](https://img.shields.io/badge/lang-en-red.svg)](README.md)
[![pt-br](https://img.shields.io/badge/lang-pt--br-green.svg)](README.pt-BR.md)

> Read this in other languages: [English](README.md), [Português do Brasil](README.pt-BR.md).
<!-- DAILYDOCS:LANG_SWITCHER_END -->

A terminal application designed to assist developers in creating structured, visually appealing, and authorship-focused README files.

<!-- DAILYDOCS:BADGES_START -->
<!-- Badges will be generated here -->
<!-- DAILYDOCS:BADGES_END -->

## Table of Contents

- [Background](#background)
- [Install](#install)
- [Usage](#usage)
- [Recent Progress](#recent-progress)
- [API](#api)
- [Contributing](#contributing)
- [License](#license)

## Background

`daily_docs` is a CLI tool that automates the generation and maintenance of project documentation. By utilizing a local `devlog.md` for tracking progress and a `daily_docs_config.md` for settings, it ensures consistent project documentation aligned with the Standard Readme format. It integrates with AI models to assist in drafting content based on project templates and developer logs.

## Install

Currently, there is no formal installation package. The project is intended to be run directly via the Dart SDK:

```bash
# Ensure you have the Dart SDK installed
dart run daily_docs.dart
```

## Usage

To use `daily_docs`, ensure the following configuration files are present in your project directory:

1. `AI_MODEL.md`: Contains the name of the Gemini model to be used.
2. `API_KEY.md`: Contains your valid API key.
3. `devlog.md`: Tracks your development entries.
4. `daily_docs_config.md`: Project-specific tool configuration.

Running the command will process the logs and update your `README.md` based on the `readme.template.md` and provided AI instructions.

## Recent Progress

<!-- DAILYDOCS:PROGRESS_START -->
- **2026-11-28**: Released version 0.1.0. Implemented terminal-based README generation logic. Introduced configuration file support (`daily_docs_config.md`) and template-based generation (`readme.template.md`). Established workflow for AI-assisted documentation via `devlog.md`.
<!-- DAILYDOCS:PROGRESS_END -->

## API

`daily_docs` relies on external configuration files to dictate its behavior:

- `devlog.md`: Stores chronological development entries.
- `daily_docs_config.md`: Defines tool behavior and preferences.
- `readme.template.md`: Defines the structure of the generated documentation.
- `prompt`: Contains instructions for the AI model to interpret and format the README content.

## Contributing

PRs accepted. Feel free to dive in! See CONTRIBUTING.md for details.

## License

Copyright © 2026 Philipi Guedes. All rights reserved.