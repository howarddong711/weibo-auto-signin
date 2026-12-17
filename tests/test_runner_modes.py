import logging
from pathlib import Path

from weibo_auto_signin import cli
from weibo_auto_signin.models import AccountCheckinResult, TopicCheckinResult


def test_private_summary_and_partial_failure(monkeypatch, caplog):
    logger = logging.getLogger("summary-case")
    monkeypatch.setattr(cli, "configure_logger", lambda _: logger)
    monkeypatch.setattr(cli, "load_accounts_config", lambda _: ["one", "two"])
    rows = [
        AccountCheckinResult(
            account_name="one", screen_name="PrivateNickname", ok=True,
            topic_results=[TopicCheckinResult(title="PrivateTopic", ok=True, message="ok")],
        ),
        AccountCheckinResult(account_name="two", ok=False, error_message="PrivateReply"),
    ]

    def mock_run(accounts, on_topic_result):
        assert on_topic_result is None
        return rows

    monkeypatch.setattr(cli, "run_accounts_checkin", mock_run)
    monkeypatch.setattr(cli, "send_notifications", lambda results, logger: None)
    with caplog.at_level(logging.INFO):
        assert cli.main(["--summary-only", "--strict"]) == 1
        assert cli.main(["--summary-only"]) == 0
    assert "1 success, 1 failed" in caplog.text
    assert "Private" not in caplog.text


def test_summary_invalid_file_does_not_echo_private_paths(monkeypatch, caplog):
    monkeypatch.setattr(cli, "configure_logger", lambda _: logging.getLogger("summary-errors"))
    assert cli.main(["--summary-only", "--config", "PrivatePath/does-not-exist"]) == 1
    assert "configuration" in caplog.text
    assert "PrivatePath" not in caplog.text


def test_actions_does_not_persist_private_inputs():
    workflow = Path(".github/workflows/checkin.yml").read_text(encoding="utf-8")
    assert "persist-credentials: false" in workflow
    assert "--summary-only --strict" in workflow
    assert "RUNNER_TEMP" in workflow
    assert "unset WEIBO_COOKIES" in workflow
    assert "pull_request" not in workflow
    assert "contents: read" in workflow
