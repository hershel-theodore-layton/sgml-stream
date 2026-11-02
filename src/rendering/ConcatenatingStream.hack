/** sgml-stream is MIT licensed, see /LICENSE. */
namespace HTL\SGMLStream;

use namespace HTL\SGMLStreamInterfaces;

final class ConcatenatingStream implements SGMLStreamInterfaces\SnippetStream {
  private string $buffer = '';
  private vec<SGMLStreamInterfaces\Snippet> $snippets = vec[];

  public function addSafeSGML(string $safe_sgml)[write_props]: void {
    $this->buffer .= $safe_sgml;
  }

  public function addSnippet(
    SGMLStreamInterfaces\Snippet $snippet,
  )[write_props]: void {
    $this->flushBuffer();
    $this->snippets[] = $snippet;
  }

  public function collect()[write_props]: vec<SGMLStreamInterfaces\Snippet> {
    $this->flushBuffer();
    $out = $this->snippets;
    $this->snippets = vec[];
    return $out;
  }

  private function flushBuffer()[write_props]: void {
    if ($this->buffer !== '') {
      $this->snippets[] = new SGMLSnippet($this->buffer);
      $this->buffer = '';
    }
  }

  public function streamOf(
    SGMLStreamInterfaces\Streamable $element,
    SGMLStreamInterfaces\Init<SGMLStreamInterfaces\Flow> $init_flow,
  )[defaults]: this {
    $me = new static();
    $element->placeIntoSnippetStream($me, $init_flow);
    return $me;
  }
}
