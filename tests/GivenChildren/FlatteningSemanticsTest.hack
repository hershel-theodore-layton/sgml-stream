/** sgml-stream is MIT licensed, see /LICENSE. */
namespace HTL\SGMLStream\Tests;

use namespace HTL\{SGMLStream, SGMLStreamInterfaces, TestChain};
use type HH\InvariantException;
use type XHPChild, stdClass;
use function HTL\Expect\{expect, expect_invoked};

<<TestChain\Discover>>
function flattening_semantics_test(TestChain\Chain $chain)[]: TestChain\Chain {
  return $chain->group(__FUNCTION__)
    ->test('nested_fragment_children_are_snapshotted', ()[defaults] ==> {
      $fragment = <MutableSnapshotFragment />;
      $tag = new element(dict[], vec[0, vec[1, $fragment, null], 4]);
      $fragment->parts = vec[9];
      expect(get_children($tag))->toEqual(vec[0, 1, 2, 3, 4]);
    })
    ->test('invalid_nested_children_are_rejected', ()[defaults] ==> {
      expect_invoked(
        () ==> new element(dict[], vec[1, vec[2, vec[new stdClass()]], 3]),
      )->toHaveThrown<InvariantException>();
    });
}

final xhp class MutableSnapshotFragment
  extends SGMLStream\RootElement
  implements SGMLStreamInterfaces\FragElement {
  const ctx INITIALIZATION_CTX = [];
  public vec<XHPChild> $parts = vec[2, 3];

  public function getFragChildren()[]: vec<XHPChild> {
    return $this->parts;
  }

  <<__Override>>
  public function placeIntoSnippetStream(
    SGMLStreamInterfaces\SnippetStream $stream,
    SGMLStreamInterfaces\Init<SGMLStreamInterfaces\Flow> $init_flow,
  )[defaults]: void {
    self::placeTraversableIntoSnippetStream($stream, $init_flow, $this->parts);
  }
}
