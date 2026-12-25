use regex::Regex;

wit_bindgen::generate!({
  path: "../wit",
  world: "regex-ops",
});

struct RegexComponent;

fn compile_pattern(pattern: &str) -> Result<Regex, String> {
  Regex::new(pattern).map_err(|err| format!("invalid regex pattern {pattern:?}: {err}"))
}

impl exports::calcit::regex::ops::Guest for RegexComponent {
  fn is_match(pattern: String, text: String) -> Result<bool, String> {
    let re = compile_pattern(&pattern)?;
    Ok(re.is_match(&text))
  }

  fn find_first(pattern: String, text: String) -> Result<Option<String>, String> {
    let re = compile_pattern(&pattern)?;
    Ok(re.find(&text).map(|m| m.as_str().to_owned()))
  }

  fn find_all(pattern: String, text: String) -> Result<Vec<String>, String> {
    let re = compile_pattern(&pattern)?;
    Ok(re.find_iter(&text).map(|m| m.as_str().to_owned()).collect())
  }

  fn split_all(pattern: String, text: String) -> Result<Vec<String>, String> {
    let re = compile_pattern(&pattern)?;
    Ok(re.split(&text).map(str::to_owned).collect())
  }

  fn replace_all(pattern: String, text: String, replacement: String) -> Result<String, String> {
    let re = compile_pattern(&pattern)?;
    Ok(re.replace_all(&text, replacement.as_str()).into_owned())
  }
}

export!(RegexComponent);
