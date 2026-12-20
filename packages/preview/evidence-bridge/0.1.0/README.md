# Evidence Bridge

Evidence Bridge is a one-column Typst resume template for changing careers. It puts the reader's strongest evidence near the top without hiding actual job titles or dates. The included sample follows a fictional retail shift lead moving into operations coordination.

## Get started

Open the template and edit `main.typ`. Replace the fictional name, email, employers, achievements, dates, and school. In the **Transferable Skills** section, name a skill from the target role, then give one concrete example from a job or project. If you don't have evidence for a skill, leave it out.

The template uses three helpers: `resume` applies the layout; `bridge` pairs a skill with evidence; and `position` preserves actual role, organization, and dates. Example:

```typ
#import "@preview/evidence-bridge:0.1.0": resume, bridge

#show: resume.with("Jordan Avery", "Target Role: Operations Coordinator")
= Transferable Skills
#bridge("Process documentation", "Wrote a closing checklist with an owner for each handoff.")
```

## Before applying

Export the PDF and paste its text into a plain-text editor. Check the order of sections, roles, and dates and follow the employer's instructions if they require another file format. For more examples, see the [Resumes ATS formatting guide](https://resumesats.com/ats-resume-format-guide/). A simple layout is not a guarantee about any applicant tracking system.

The package is available under the [MIT License](LICENSE). You may use, modify, and distribute your own completed resume made from the template without restriction.
