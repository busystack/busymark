# Writerside projects and modules

A Writerside project can contain one or more help modules. Each module has its
own configuration, topics and [instances](instances.md). Open the project root
to work across discovered modules, or open an individual module folder for a
smaller workspace.

## Create a project

1. Choose **New → New Writerside Project** and select the parent location.
2. Enter **Project name**, **Directory name**, **Instance name**, **Instance
   ID** and **Start topic title**. The directory is created under the selected
   location. Use the lowercase identifier format shown for the instance ID.
3. Choose **Create**. BusyMark opens the project and its first Markdown topic.

## Open an existing project

Choose **Open → Open Folder or Writerside Project**. BusyMark uses
`writerside.cfg` or `project.ihp` to discover modules. Select a module in the
**Table of Contents** header when multiple modules are available, then select
an instance. **Files** gives you access to project sources and resources.
**Topics** search finds topics across discovered modules, including topics
outside the selected instance.

Keep declared topic, image and resource locations inside the project structure
and use **Validate** to check configuration and references.
[Writerside help modules](https://www.jetbrains.com/help/writerside/help-modules.html)
