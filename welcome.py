import marimo

__generated_with = "0.26.1"
app = marimo.App(width="medium")


@app.cell
def _():
    import marimo as mo

    mo.md(
        """
        # Welcome to marimo on Railway

        This notebook lives on your Railway volume (`/data`), so it
        survives redeploys. Edit a cell and every dependent cell
        re-runs automatically — no hidden state.

        Try the slider below, then create your own notebook from
        the home page. The upstream tutorials are in the
        `tutorials/` folder.
        """
    )
    return (mo,)


@app.cell
def _(mo):
    slider = mo.ui.slider(start=1, stop=20, value=5, label="Rows")
    slider
    return (slider,)


@app.cell
def _(mo, slider):
    import pandas as pd

    df = pd.DataFrame(
        {"n": range(1, slider.value + 1), "square": [i * i for i in range(1, slider.value + 1)]}
    )
    mo.ui.table(df)
    return


if __name__ == "__main__":
    app.run()
